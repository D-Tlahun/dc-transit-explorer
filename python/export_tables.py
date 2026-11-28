import pathlib

import duckdb

out = pathlib.Path("data/processed")
out.mkdir(parents=True, exist_ok=True)
con = duckdb.connect("data/transit.duckdb")

tables = {
    # one row per bus stop / rail station, with location and weekday/Sat/Sun metrics
    "stations": """
        SELECT s.mode || ':' || s.station_id AS station_key, s.mode, s.station_id AS stop_id, s.stop_name,
               p.lat, p.lon, s.routes_served, s.wkday_trips, s.wkday_headway_min,
               s.wkday_peak_tph, s.wkday_evening_tph, s.sat_trips, s.sun_trips
        FROM station_summary s
        JOIN (SELECT 'bus' AS mode, stop_id, lat, lon FROM bus_stops
              UNION ALL
              SELECT 'rail', stop_id, lat, lon FROM rail_stations) p
          ON p.mode = s.mode AND p.stop_id = s.station_id
        ORDER BY s.mode, s.station_id
    """,
    # one row per census tract: population, income, service within 800 m, gap score
    "tract_gap": "SELECT * FROM tract_gap ORDER BY geoid",
    # one row per rail station: bus feed within 400 m (all 98 stations)
    "rail_feeders": "SELECT * FROM rail_feeders ORDER BY station_id",
    # average trips per stop/station by hour, mode and day type
    "hourly_profile": """
        WITH n AS (SELECT mode, day_type, COUNT(*) AS stations FROM station_metrics GROUP BY ALL),
             h AS (SELECT mode, day_type, service_hour, SUM(trips) AS trips FROM station_hourly GROUP BY ALL)
        SELECT h.mode, h.day_type, h.service_hour,
               ROUND(h.trips * 1.0 / n.stations, 2) AS avg_trips_per_station
        FROM h JOIN n ON n.mode = h.mode AND n.day_type = h.day_type
        ORDER BY 1, 2, 3
    """,
}

for name, query in tables.items():
    path = (out / f"{name}.csv").as_posix()
    con.sql(f"COPY ({query}) TO '{path}' (HEADER, DELIMITER ',')")
    n = con.sql(f"SELECT COUNT(*) FROM read_csv('{path}')").fetchone()[0]
    size_kb = (out / f"{name}.csv").stat().st_size / 1024
    print(f"{name:15} {n:>7,} rows  {size_kb:>8,.0f} KB")
