import logging
import sys
from datetime import datetime
from pathlib import Path

import pandas as pd

from schema_check import check_schema

# Optional: python src/ingest_bronze.py some_folder
RAW_DIR = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("data/raw")
BRONZE_DIR = Path("data/bronze")
LOG_FILE = Path("logs/pipeline.log")

BRONZE_DIR.mkdir(parents=True, exist_ok=True)
LOG_FILE.parent.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
)


def ingest_file(csv_path):
    """Copy one raw CSV into Bronze, after checking its columns."""
    table_name = csv_path.stem

    df = pd.read_csv(csv_path, dtype=str)

    # ---- schema guard ----
    missing, extra = check_schema(table_name, df.columns)
    if missing:
        message = (
            f"REJECTED {csv_path.name}: missing required columns {sorted(missing)}; "
            f"unexpected columns {sorted(extra)}. Bronze keeps the last good copy."
        )
        print(message)
        logging.error(message)
        return
    if extra:
        message = f"WARNING {csv_path.name}: new columns {sorted(extra)} (kept in Bronze)"
        print(message)
        logging.warning(message)
    # ---- end of guard ----

    df["_source_file"] = csv_path.name
    df["_ingested_at"] = datetime.now().isoformat(timespec="seconds")

    out_path = BRONZE_DIR / f"{table_name}.parquet"
    df.to_parquet(out_path, index=False)

    message = f"Ingested {csv_path.name}: {len(df)} rows -> {out_path}"
    print(message)
    logging.info(message)


def main():
    csv_files = sorted(RAW_DIR.glob("*.csv"))
    logging.info("Bronze run started: %d files found in %s", len(csv_files), RAW_DIR)

    for csv_path in csv_files:
        try:
            ingest_file(csv_path)
        except Exception as error:
            logging.error("Failed on %s: %s", csv_path.name, error)
            print(f"FAILED on {csv_path.name}: {error}")

    logging.info("Bronze run finished")


if __name__ == "__main__":
    main()