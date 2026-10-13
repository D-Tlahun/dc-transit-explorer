"""Load WMATA bus and rail GTFS static files into a local DuckDB database.

Run from the repo root:  python python/load_gtfs.py
Creates data/transit.duckdb (ignored by git) with tables:
stops, routes, trips, stop_times -- each tagged with a `mode` column ('bus' or 'rail').
"""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
DB_PATH = ROOT / "data" / "transit.duckdb"

TABLES = ["stops", "routes", "trips", "stop_times"]


def read_feed(mode: str, table: str) -> str:
    path = (RAW / mode / f"{table}.txt").as_posix()
    # all_varchar avoids type clashes (bus stop_ids are numeric, rail are text,
    # and GTFS times can exceed 24:00:00). We cast specific columns afterwards.
    return f"SELECT '{mode}' AS mode, * FROM read_csv('{path}', header=true, all_varchar=true)"


def main() -> None:
    for mode in ("bus", "rail"):
        for table in TABLES:
            f = RAW / mode / f"{table}.txt"
            if not f.exists():
                raise SystemExit(f"Missing file: {f}")

    con = duckdb.connect(str(DB_PATH))

    for table in TABLES:
        print(f"Loading {table}...")
        union = f"{read_feed('bus', table)} UNION ALL BY NAME {read_feed('rail', table)}"
        if table == "stops":
            sql = f"""
                CREATE OR REPLACE TABLE stops AS
                SELECT * REPLACE (
                    TRY_CAST(stop_lat AS DOUBLE) AS stop_lat,
                    TRY_CAST(stop_lon AS DOUBLE) AS stop_lon
                )
                FROM ({union})
            """
        else:
            sql = f"CREATE OR REPLACE TABLE {table} AS {union}"
        con.execute(sql)

    print("\n=== Row counts by mode ===")
    for table in TABLES:
        rows = con.execute(
            f"SELECT mode, COUNT(*) FROM {table} GROUP BY mode ORDER BY mode"
        ).fetchall()
        print(table, dict(rows))

    print("\n=== Sanity checks ===")
    missing_coords = con.execute(
        "SELECT mode, COUNT(*) FROM stops WHERE stop_lat IS NULL OR stop_lon IS NULL GROUP BY mode"
    ).fetchall()
    print("Stops missing coordinates:", missing_coords or "none")

    orphans = con.execute(
        """
        SELECT st.mode, COUNT(DISTINCT st.stop_id)
        FROM stop_times st
        LEFT JOIN stops s ON s.mode = st.mode AND s.stop_id = st.stop_id
        WHERE s.stop_id IS NULL
        GROUP BY st.mode
        """
    ).fetchall()
    print("stop_times stop_ids not found in stops:", orphans or "none")

    dup_stops = con.execute(
        "SELECT COUNT(*) FROM (SELECT mode, stop_id FROM stops GROUP BY ALL HAVING COUNT(*) > 1)"
    ).fetchone()[0]
    print("Duplicate (mode, stop_id) rows in stops:", dup_stops)

    con.close()
    print(f"\nDone. Database written to {DB_PATH}")


if __name__ == "__main__":
    main()
