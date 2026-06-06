import pandas as pd

from _db import DATA_DIR, TARGET_SCHEMA, get_engine


TARGET_TABLE = "Calendar"
CHUNK_SIZE = 50_000


def parse_price(value) -> float | None:
    if pd.isna(value):
        return None
    cleaned = str(value).replace("$", "").replace(",", "").strip()
    if not cleaned:
        return None
    return float(cleaned)


def parse_available(value) -> int | None:
    if pd.isna(value):
        return None
    normalized = str(value).strip().lower()
    if normalized in {"t", "true", "1"}:
        return 1
    if normalized in {"f", "false", "0"}:
        return 0
    return None


def clean_chunk(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()
    df.columns = [col.strip() for col in df.columns]
    df["date"] = pd.to_datetime(df["date"], errors="coerce")
    df["price"] = df["price"].apply(parse_price)
    if "adjusted_price" in df.columns:
        df["adjusted_price"] = df["adjusted_price"].apply(parse_price)
    df["available"] = df["available"].apply(parse_available)
    return df


def run() -> None:
    engine = get_engine()
    csv_path = DATA_DIR / "calendar.csv"
    total_rows = 0
    first_chunk = True

    for chunk in pd.read_csv(csv_path, chunksize=CHUNK_SIZE, low_memory=False):
        cleaned = clean_chunk(chunk)
        cleaned.to_sql(
            TARGET_TABLE,
            engine,
            schema=TARGET_SCHEMA,
            if_exists="replace" if first_chunk else "append",
            index=False,
        )
        total_rows += len(cleaned)
        first_chunk = False
        print(f"Loaded {total_rows} rows so far into {TARGET_SCHEMA}.{TARGET_TABLE}")

    print(f"Finished loading {total_rows} rows into {TARGET_SCHEMA}.{TARGET_TABLE}")


if __name__ == "__main__":
    run()
