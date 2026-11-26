import logging
from datetime import datetime
from pathlib import Path

import pandas as pd

RAW_DIR = Path("data/raw")
BRONZE_DIR = Path("data/bronze")
LOG_FILE = Path("logs/pipeline.log")

# Make sure the folders exist
BRONZE_DIR.mkdir(parents=True, exist_ok=True)
LOG_FILE.parent.mkdir(parents=True, exist_ok=True)

# Write a record of what happens into logs/pipeline.log
logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
)


def ingest_file(csv_path):
    """Copy one raw CSV into Bronze, adding two bookkeeping columns."""
    table_name = csv_path.stem  # file name without ".csv"

    # dtype=str -> keep everything as text, no guessing
    df = pd.read_csv(csv_path, dtype=str)

    df["_source_file"] = csv_path.name
    df["_ingested_at"] = datetime.now().isoformat(timespec="seconds")

    out_path = BRONZE_DIR / f"{table_name}.parquet"
    df.to_parquet(out_path, index=False)

    message = f"Ingested {csv_path.name}: {len(df)} rows -> {out_path}"
    print(message)
    logging.info(message)


def main():
    csv_files = sorted(RAW_DIR.glob("*.csv"))
    logging.info("Bronze run started: %d files found", len(csv_files))

    for csv_path in csv_files:
        try:
            ingest_file(csv_path)
        except Exception as error:
            logging.error("Failed on %s: %s", csv_path.name, error)
            print(f"FAILED on {csv_path.name}: {error}")

    logging.info("Bronze run finished")


if __name__ == "__main__":
    main()