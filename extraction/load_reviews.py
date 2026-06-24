import pandas as pd

from _db import DATA_DIR, TARGET_SCHEMA, get_engine


REVIEW_FILES = ["reviews_sentiment.csv"]
TARGET_TABLE = "Reviews"


def load_dataframe() -> pd.DataFrame:
    frames = [pd.read_csv(DATA_DIR / name, low_memory=False) for name in REVIEW_FILES]
    df = pd.concat(frames, ignore_index=True)
    df.columns = [col.strip() for col in df.columns]
    df["date"] = pd.to_datetime(df["date"], errors="coerce")
    df = df.drop_duplicates(subset=["id"], keep="first")
    return df


def run() -> None:
    df = load_dataframe()
    engine = get_engine()
    df.to_sql(TARGET_TABLE, engine, schema=TARGET_SCHEMA, if_exists="replace", index=False)
    print(f"Loaded {len(df)} rows into {TARGET_SCHEMA}.{TARGET_TABLE}")


if __name__ == "__main__":
    run()
