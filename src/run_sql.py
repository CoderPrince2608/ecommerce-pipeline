import sys
from pathlib import Path

from sqlalchemy import text

from db import get_engine


def run_sql_file(path):
    sql = Path(path).read_text(encoding="utf-8")
    engine = get_engine()
    # begin() = one transaction: either everything succeeds, or nothing changes
    with engine.begin() as conn:
        conn.execute(text(sql))
    print(f"Ran {path}")


if __name__ == "__main__":
    run_sql_file(sys.argv[1])