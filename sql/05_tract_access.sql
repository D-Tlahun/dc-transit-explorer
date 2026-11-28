-- Step 5c: tract-level access scores (weekday service, 800 m catchment).

CREATE OR REPLACE MACRO hav_m(lat1, lon1, lat2, lon2) AS
    2 * 6371000 * asin(sqrt(
        pow(sin(radians(lat2 - lat1) / 2), 2) +
        cos(radians(lat1)) * cos(radians(lat2)) * pow(sin(radians(lon2 - lon1) / 2), 2)));

CREATE OR REPLACE TABLE tract_access AS
WITH bus_d AS (
    SELECT c.geoid, b.stop_id, hav_m(c.lat, c.lon, b.lat, b.lon) AS d
    FROM tract_centroids c CROSS JOIN bus_stops b
),
bus AS (
    SELECT d.geoid,
           COUNT(*) AS bus_stops_800m,
           SUM(m.peak_trips_per_hr) AS bus_peak_tph,
           SUM(m.evening_trips_per_hr) AS bus_eve_tph
    FROM bus_d d
    JOIN station_metrics m
      ON m.mode = 'bus' AND m.day_type = 'weekday' AND m.station_id = d.stop_id
    WHERE d.d <= 800
    GROUP BY d.geoid
),
rail_d AS (
    SELECT c.geoid, r.stop_id, r.stop_name, hav_m(c.lat, c.lon, r.lat, r.lon) AS d
    FROM tract_centroids c CROSS JOIN rail_stations r
),
rail AS (
    SELECT d.geoid,
           MIN(d.d) AS nearest_rail_m,
           arg_min(d.stop_name, d.d) AS nearest_rail,
           COUNT(*) FILTER (WHERE d.d <= 800) AS rail_stations_800m,
           SUM(CASE WHEN d.d <= 800 THEN m.peak_trips_per_hr END) AS rail_peak_tph,
           SUM(CASE WHEN d.d <= 800 THEN m.evening_trips_per_hr END) AS rail_eve_tph
    FROM rail_d d
    JOIN station_metrics m
      ON m.mode = 'rail' AND m.day_type = 'weekday' AND m.station_id = d.stop_id
    GROUP BY d.geoid
)
SELECT t.geoid,
       regexp_extract(t.tract_name, 'Census Tract ([0-9.]+)', 1) AS tract,
       t.population,
       t.median_income,
       COALESCE(bus.bus_stops_800m, 0) AS bus_stops_800m,
       ROUND(COALESCE(bus.bus_peak_tph, 0), 1) AS bus_peak_tph,
       COALESCE(rail.rail_stations_800m, 0) AS rail_stations_800m,
       ROUND(rail.nearest_rail_m, 0) AS nearest_rail_m,
       rail.nearest_rail,
       ROUND(COALESCE(bus.bus_peak_tph, 0) + COALESCE(rail.rail_peak_tph, 0), 1) AS peak_tph,
       ROUND(COALESCE(bus.bus_eve_tph, 0) + COALESCE(rail.rail_eve_tph, 0), 1) AS evening_tph,
       ROUND(t.population / NULLIF(COALESCE(bus.bus_peak_tph, 0) + COALESCE(rail.rail_peak_tph, 0), 0), 1)
           AS people_per_peak_tph
FROM census_tracts t
LEFT JOIN bus  ON bus.geoid  = t.geoid
LEFT JOIN rail ON rail.geoid = t.geoid;

SELECT COUNT(*) AS tracts_scored FROM tract_access;
