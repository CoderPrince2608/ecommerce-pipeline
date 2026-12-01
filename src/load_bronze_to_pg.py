import logging
from pathlib import Path

import pandas as pd

from db import get_engine

BRONZE_DIR = Path("data/bronze")
LOG_FILE = Path("logs/pipeline.log")

logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
)

# Parquet file name  ->  table name in PostgreSQL
TABLES = {
    "olist_orders_dataset": "orders",
    "olist_customers_dataset": "customers",
    "olist_order_items_dataset": "order_items",
    "olist_order_payments_dataset": "order_payments",
}


def main():
    engine = get_engine()
    for file_name, table_name in TABLES.items():
        df = pd.read_parquet(BRONZE_DIR / f"{file_name}.parquet")

        # if_exists="replace": re-running gives the same result, no doubled rows
        df.to_sql(
            table_name,
            engine,
            schema="bronze",
            if_exists="replace",
            index=False,
            chunksize=1000,
            method="multi",
        )

        message = f"Loaded bronze.{table_name}: {len(df)} rows"
        print(message)
        logging.info(message)


if __name__ == "__main__":
    main()    