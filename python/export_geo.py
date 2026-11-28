import duckdb

con = duckdb.connect("data/transit.duckdb")

con.sql("""
    COPY (
        SELECT s.mode || ':' || s.station_id AS station_key, s.mode, s.station_id AS stop_id, s.stop_name,
               p.lat, p.lon,
               CAST(p.lat AS VARCHAR) || ',' || CAST(p.lon AS VARCHAR) AS location,
               s.routes_served, s.wkday_trips, s.wkday_headway_min,
               s.wkday_peak_tph, s.wkday_evening_tph, s.sat_trips, s.sun_trips
        FROM station_summary s
        JOIN (SELECT 'bus' AS mode, stop_id, lat, lon FROM bus_stops
              UNION ALL
              SELECT 'rail', stop_id, lat, lon FROM rail_stations) p
          ON p.mode = s.mode AND p.stop_id = s.station_id
        ORDER BY s.mode, s.station_id
    ) TO 'data/processed/stations_geo.csv' (HEADER, DELIMITER ',')
""")

con.sql("""
    COPY (
        SELECT g.geoid, 'Tract ' || g.tract AS tract_label, g.population, g.median_income,
               g.bus_stops_800m, g.rail_stations_800m, g.nearest_rail_m, g.nearest_rail,
               g.peak_trips_hr, g.eve_trips_hr, g.land_sqmi, g.pop_per_sqmi, g.people_per_peak_trip,
               CAST(c.lat AS VARCHAR) || ',' || CAST(c.lon AS VARCHAR) AS location
        FROM tract_gap g
        JOIN tract_centroids c ON c.geoid = g.geoid
        ORDER BY g.geoid
    ) TO 'data/processed/neighborhoods_geo.csv' (HEADER, DELIMITER ',')
""")

for name in ("stations_geo", "neighborhoods_geo"):
    n = con.sql(f"SELECT COUNT(*) FROM read_csv('data/processed/{name}.csv')").fetchone()[0]
    print(f"{name}: {n:,} rows")
