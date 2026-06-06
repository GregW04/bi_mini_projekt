# Airbnb Valencia — BI Pipeline

> Informator inwestycyjny dotyczący nieruchomości krótkoterminowego wynajmu w Walencji (Hiszpania).

Zespół: Grzegorz Wiącek, Mateusz Pilecki, Julia Młyńczak, Daniel Kosiorek

---

## Overview

This repository implements a full BI pipeline for the Airbnb Valencia dataset (Inside Airbnb, September 2025 snapshot).

```
CSV files  →  Extract schema (SQL Server)  →  Staging schema (SQL Server)  →  Power BI
             (Python / pandas)                (dbt transformations)
```

The target model is a **Fact Constellation** (star schema with three fact tables):

| Table | Grain | Purpose |
|---|---|---|
| `Fact_Listing_Snapshot` | listing × scrape date | Periodic snapshot of prices, revenue, occupancy |
| `Fact_Reviews` | one review | Review history with sentiment flag |
| `Fact_Calendar` | listing × calendar day | Daily availability and pricing |

Shared dimensions: `Dim_Date`, `Dim_Host`, `Dim_Listing`, `Dim_Localization`, `Dim_Reviewer`.

---

## Repository structure

```
mini_projekt_repo/
├── data/                          # CSV source files (see Data section below)
├── source_mapping.md              # attribute-level mapping of all sources
├── extraction/
│   ├── .dlt/
│   │   ├── secrets.toml           # credential placeholders (fill in locally)
│   │   └── config.toml
│   ├── requirements.txt
│   ├── _db.py                     # shared DB connection helper
│   ├── load_listings.py           # listings-4 + listings-5 → Extract.Listings
│   ├── load_reviews.py            # reviews-3 + reviews-4 → Extract.Reviews (+sentiment)
│   ├── load_calendar.py           # calendar.csv → Extract.Calendar (chunked, 2.86 M rows)
│   └── load_neighbourhoods.py     # neighbourhoods.csv → Extract.Neighbourhoods
└── transformation/
    ├── dbt_project.yml
    ├── profiles.yml               # connection placeholders (fill in locally)
    └── models/
        ├── staging/               # 4 staging views (type casts + dedup)
        └── marts/                 # 5 dims + 3 facts + schema tests
```

---

## Prerequisites

| Requirement | Notes |
|---|---|
| Python 3.12 | Recommended; 3.10+ should work |
| SQL Server | Source + target; can be the same instance |
| ODBC Driver 18 | [Download](https://learn.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server) |
| dbt-core + dbt-sqlserver | Installed in step 3 |

---

## Setup

### 1. Clone and enter the repo

```bash
git clone <your-repo-url>
cd mini_projekt_repo
```

### 2. Place data files

Download the Inside Airbnb Valencia snapshot files and put them in `data/`:

| File | Source |
|---|---|
| `listings-4.csv` | Inside Airbnb — Valencia (June 2025 scrape) |
| `listings-5.csv` | Inside Airbnb — Valencia (September 2025 scrape) |
| `reviews-3.csv` | Inside Airbnb — Valencia reviews (snapshot 3) |
| `reviews-4.csv` | Inside Airbnb — Valencia reviews (snapshot 4) |
| `calendar.csv` | Inside Airbnb — Valencia calendar |

`data/neighbourhoods.csv` is already committed (88-row reference file).

### 3. Configure credentials

Copy the example env file and fill in your SQL Server connection string:

```bash
cp .env.example .env
# then edit .env
```

Alternatively, uncomment and fill in `extraction/_db.py` directly (do not commit that change).

Also fill in `transformation/profiles.yml` with your `server`, `database`, `user`, and `password`.

### 4. Create database schemas

Run this once in your target SQL Server database (e.g. `AIRBNB_BI`):

```sql
CREATE SCHEMA Extract;
CREATE SCHEMA Staging;
```

### 5. Install Python dependencies

```bash
cd extraction
pip install -r requirements.txt
```

### 6. Run extraction

```bash
# from extraction/
python load_listings.py       # ~29 800 rows
python load_reviews.py        # ~835 000 rows (includes TextBlob sentiment — takes a few minutes)
python load_calendar.py       # 2.86 M rows, loaded in 50 000-row chunks
python load_neighbourhoods.py # 88 rows
```

### 7. Run dbt transformations

```bash
cd ../transformation
pip install dbt-core dbt-sqlserver

dbt debug --profiles-dir .              # verify connection
dbt run   --profiles-dir .              # build all models
dbt test  --profiles-dir .              # run data quality tests
```

---

## Data model

```
Dim_Date ──────────────────────────────────┐
Dim_Host ──────────────────────────────────┤
Dim_Listing ───────────────────────────────┼── Fact_Listing_Snapshot
Dim_Localization ──────────────────────────┘

Dim_Date ──────────────┐
Dim_Listing ───────────┼── Fact_Reviews
Dim_Reviewer ──────────┘

Dim_Date ──────────────┐
Dim_Listing ───────────┴── Fact_Calendar
```

### Key computed columns

| Column | Model | Logic |
|---|---|---|
| `host_type` | `dim_host` | `single-listing / multi-listing / mega-portfolio` (based on `host_listings_count`) |
| `stay_category` | `dim_listing` | `1-2 / 3-6 / 7 / 14+` nights |
| `bedroom_category` | `dim_listing` | `Studio / 1 / 2 / 3 / 4+` |
| `price_category` | `fact_listing_snapshot` | `LOW / MEDIUM / HIGH / PREMIUM` |
| `revenue_per_guest` | `fact_listing_snapshot` | `estimated_revenue_l365d / accommodates` |
| `sentiment` | `fact_reviews` | `1` (positive) / `0` (negative) via TextBlob polarity |
| `season` | `dim_date` | `Winter / Spring / Summer / Autumn` |

---

## Connecting Power BI

1. Open Power BI Desktop
2. **Get Data → SQL Server**
3. Server: your SQL Server host; Database: `AIRBNB_BI`
4. Connection mode: **DirectQuery**
5. Select all tables from the `Staging` schema

---

## Notes

- `calendar-3.csv` is empty and skipped by `load_calendar.py`.
- `listings-4.csv` and `listings-5.csv` represent two scrape snapshots (June and September 2025). Both are loaded into `Extract.Listings`; the fact table uses `(listing_id, scrape_id)` as grain so both snapshots are preserved for trend analysis.
- The `reviews_per_month` and `review_scores_*` columns contain NULLs for listings with no reviews — this is expected and handled in dbt models with `COALESCE` where needed.
