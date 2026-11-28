-- Step 5d: count distinct trips passing within 800 m, instead of summing stop-level rates.

CREATE OR REPLACE MACRO hav_m(lat1, lon1, lat2, lon2) AS
    2 * 6371000 * asin(sqrt(
        pow(sin(radians(lat2 - lat1) / 2), 2) +
        cos(radians(lat1)) * cos(radians(lat2)) * pow(sin(radians(lon2 - lon1) / 2), 2)));

CREATE OR REPLACE TABLE tract_stops AS
SELECT c.geoid, 'bus' AS mode, b.stop_id AS station_id
FROM tract_centroids c CROSS JOIN bus_stops b
WHERE hav_m(c.lat, c.lon, b.lat, b.lon) <= 800
UNION ALL
SELECT c.geoid, 'rail' AS mode, r.stop_id AS station_id
FROM tract_centroids c CROSS JOIN rail_stations r
WHERE hav_m(c.lat, c.lon, r.lat, r.lon) <= 800;

CREATE OR REPLACE TABLE tract_gap AS
WITH svc AS (
    SELECT ts.geoid,
           COUNT(DISTINCT CASE WHEN v.minute_of_day BETWEEN 420 AND 599
                               THEN v.mode || ':' || v.trip_id END) / 3.0 AS peak_trips_hr,
           COUNT(DISTINCT CASE WHEN v.minute_of_day BETWEEN 1200 AND 1439
                               THEN v.mode || ':' || v.trip_id END) / 4.0 AS eve_trips_hr
    FROM tract_stops ts
    JOIN stop_visits v
      ON v.day_type = 'weekday' AND v.mode = ts.mode AND v.station_id = ts.station_id
    GROUP BY ts.geoid
)
SELECT a.geoid, a.tract, a.population, a.median_income,
       a.bus_stops_800m, a.rail_stations_800m, a.nearest_rail_m, a.nearest_rail,
       ROUND(COALESCE(s.peak_trips_hr, 0), 1) AS peak_trips_hr,
       ROUND(COALESCE(s.eve_trips_hr, 0), 1) AS eve_trips_hr,
       ROUND(c.land_sqmi, 2) AS land_sqmi,
       ROUND(a.population / NULLIF(c.land_sqmi, 0), 0) AS pop_per_sqmi,
       ROUND(a.population / NULLIF(s.peak_trips_hr, 0), 1) AS people_per_peak_trip
FROM tract_access a
JOIN tract_centroids c USING (geoid)
LEFT JOIN svc s USING (geoid);

SELECT COUNT(*) AS tracts FROM tract_gap;
