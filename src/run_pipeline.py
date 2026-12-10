import logging
from pathlib import Path

from run_sql import run_sql_file

logging.basicConfig(
    filename="logs/pipeline.log",
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
)


def main():
    # runs 01_..., 02_..., ... 06_... in order (00 and sim_ files are skipped)
    sql_files = sorted(Path("sql").glob("0[1-9]_*.sql"))
    logging.info("Pipeline run started: %d SQL files", len(sql_files))

    for sql_file in sql_files:
        try:
            run_sql_file(sql_file)
            logging.info("OK %s", sql_file.name)
        except Exception as error:
            logging.error("FAILED %s: %s", sql_file.name, error)
            print(f"FAILED {sql_file.name}: {error}")
            raise SystemExit(1)  # stop here: later steps depend on earlier ones

    logging.info("Pipeline run finished")
    print("Pipeline finished OK")


if __name__ == "__main__":
    main()