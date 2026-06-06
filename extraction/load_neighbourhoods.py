import pandas as pd

from _db import DATA_DIR, TARGET_SCHEMA, get_engine


TARGET_TABLE = "Neighbourhoods"


def load_dataframe() -> pd.DataFrame:
    df = pd.read_csv(DATA_DIR / "neighbourhoods.csv")
    df.columns = [col.strip() for col in df.columns]
    return df.drop_duplicates()


def run() -> None:
    df = load_dataframe()
    engine = get_engine()
    df.to_sql(TARGET_TABLE, engine, schema=TARGET_SCHEMA, if_exists="replace", index=False)
    print(f"Loaded {len(df)} rows into {TARGET_SCHEMA}.{TARGET_TABLE}")


if __name__ == "__main__":
    run()
