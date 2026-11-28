import duckdb

con = duckdb.connect("data/transit.duckdb")
con.sql("""
    COPY (
        SELECT geoid, mode || ':' || station_id AS station_key
        FROM tract_stops
        ORDER BY geoid, station_key
    ) TO 'data/processed/tract_stations.csv' (HEADER, DELIMITER ',')
""")
n = con.sql("SELECT COUNT(*) FROM read_csv('data/processed/tract_stations.csv')").fetchone()[0]
print(f"tract_stations: {n:,} rows")
