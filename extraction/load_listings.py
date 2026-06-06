import pandas as pd

from _db import DATA_DIR, TARGET_SCHEMA, get_engine
# DATA_DIR = Path(__file__).resolve().parents[1] / "data"

LISTING_FILES = ["listings-4.csv", "listings-5.csv"]
TARGET_TABLE = "Listings"
BOOLEAN_COLUMNS = [
    "host_is_superhost",
    "host_has_profile_pic",
    "host_identity_verified",
    "instant_bookable",
]
PERCENT_COLUMNS = ["host_response_rate", "host_acceptance_rate"]


def parse_price(value) -> float | None:
    if pd.isna(value):
        return None
    cleaned = str(value).replace("$", "").replace(",", "").strip()
    if not cleaned:
        return None
    return float(cleaned)


def parse_percent(value) -> float | None:
    if pd.isna(value):
        return None
    cleaned = str(value).replace("%", "").strip()
    if not cleaned:
        return None
    return float(cleaned)


def parse_bool(value) -> int | None:
    if pd.isna(value):
        return None
    normalized = str(value).strip().lower()
    if normalized in {"t", "true", "1"}:
        return 1
    if normalized in {"f", "false", "0"}:
        return 0
    return None


def load_dataframe() -> pd.DataFrame:
    frames = [pd.read_csv(DATA_DIR / name, low_memory=False) for name in LISTING_FILES]
    df = pd.concat(frames, ignore_index=True)
    df.columns = [col.strip() for col in df.columns]

    df["price"] = df["price"].apply(parse_price)
    for col in PERCENT_COLUMNS:
        if col in df.columns:
            df[col] = df[col].apply(parse_percent)
    for col in BOOLEAN_COLUMNS:
        if col in df.columns:
            df[col] = df[col].apply(parse_bool)

    date_cols = ["host_since", "last_scraped", "calendar_last_scraped", "first_review", "last_review"]
    for col in date_cols:
        if col in df.columns:
            df[col] = pd.to_datetime(df[col], errors="coerce")

    df = df.drop_duplicates(subset=["id", "scrape_id"], keep="first")
    return df


def run() -> None:
    df = load_dataframe()
    engine = get_engine()
    df.to_sql(TARGET_TABLE, engine, schema=TARGET_SCHEMA, if_exists="replace", index=False)
    print(f"Loaded {len(df)} rows into {TARGET_SCHEMA}.{TARGET_TABLE}")


if __name__ == "__main__":
    run()
