"""Run a .sql file against data/transit.duckdb and print the last result.

Usage (from repo root):  python python/run_sql.py sql/01_views.sql
"""
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
DB_PATH = ROOT / "data" / "transit.duckdb"


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("Usage: python python/run_sql.py <file.sql>")
    sql_file = Path(sys.argv[1])
    if not sql_file.is_absolute():
        sql_file = ROOT / sql_file
    sql = sql_file.read_text(encoding="utf-8")

    con = duckdb.connect(str(DB_PATH))
    result = con.execute(sql)
    if result.description:
        cols = [d[0] for d in result.description]
        rows = result.fetchall()
        widths = [max(len(str(c)), *(len(str(r[i])) for r in rows)) for i, c in enumerate(cols)]
        print("  ".join(str(c).ljust(w) for c, w in zip(cols, widths)))
        print("  ".join("-" * w for w in widths))
        for r in rows:
            print("  ".join(str(v).ljust(w) for v, w in zip(r, widths)))
    con.close()


if __name__ == "__main__":
    main()
