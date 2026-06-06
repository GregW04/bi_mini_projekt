# Mini Projekt Repo - Source Mapping for Star Schema

Airbnb Valencia (Inside Airbnb snapshot) — Fact Constellation model.

## Dimensions
- `Dim_Date` — calendar spine (2010 → latest calendar date)
- `Dim_Host` — unique hosts from listings
- `Dim_Listing` — unique listings (latest scrape)
- `Dim_Localization` — neighbourhoods + districts (okręgi)
- `Dim_Reviewer` — unique reviewers from reviews

## Facts
- `Fact_Listing_Snapshot` — grain: one row per `(listing_id, scrape_id)`; periodic snapshot of listing metrics
- `Fact_Reviews` — grain: one row per review
- `Fact_Calendar` — grain: one row per `(listing_id, date)`; daily availability and pricing

## Source Files (`data/`)

| File | Rows | Target table |
|---|---|---|
| `listings-4.csv` + `listings-5.csv` | ~29,803 | `Extract.Listings` |
| `reviews-3.csv` + `reviews-4.csv` | ~835k deduped | `Extract.Reviews` |
| `calendar.csv` | 2,863,060 | `Extract.Calendar` |
| `neighbourhoods.csv` | 88 | `Extract.Neighbourhoods` |

## Key source attributes

### Listings → Dim_Host, Dim_Listing, Dim_Localization, Fact_Listing_Snapshot
- `id`, `scrape_id`, `last_scraped`, `host_id`, `host_name`, `host_since`, `host_is_superhost`
- `host_response_time`, `host_response_rate`, `host_acceptance_rate`, `host_listings_count`
- `neighbourhood_cleansed`, `neighbourhood_group_cleansed`, `latitude`, `longitude`
- `property_type`, `room_type`, `accommodates`, `bathrooms`, `bedrooms`, `beds`
- `price`, `minimum_nights`, `maximum_nights`, `instant_bookable`, `license`
- `availability_365`, `estimated_occupancy_l365d`, `estimated_revenue_l365d`
- `number_of_reviews`, `number_of_reviews_ltm`, `reviews_per_month`
- `review_scores_rating`, `review_scores_cleanliness`, `review_scores_location`

### Reviews → Dim_Reviewer, Fact_Reviews
- `id`, `listing_id`, `date`, `reviewer_id`, `reviewer_name`, `comments`, `sentiment` (computed)

### Calendar → Fact_Calendar
- `listing_id`, `date`, `available`, `price`, `adjusted_price`, `minimum_nights`, `maximum_nights`

### Neighbourhoods → Dim_Localization
- `neighbourhood_group`, `neighbourhood`

## Grain assumptions
- `Fact_Listing_Snapshot`: `(listing_id, scrape_id)` — June and September 2025 snapshots
- `Fact_Reviews`: one row per `review.id`
- `Fact_Calendar`: one row per `(listing_id, date)`
