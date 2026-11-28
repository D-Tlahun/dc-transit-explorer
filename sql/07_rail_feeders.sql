-- Step 6: bus feed at each rail station (400 m, weekday).

CREATE OR REPLACE MACRO hav_m(lat1, lon1, lat2, lon2) AS
    2 * 6371000 * asin(sqrt(
        pow(sin(radians(lat2 - lat1) / 2), 2) +
        cos(radians(lat1)) * cos(radians(lat2)) * pow(sin(radians(lon2 - lon1) / 2), 2)));

CREATE OR REPLACE TABLE rail_feed_stops AS
SELECT r.stop_id AS station_id, b.stop_id AS bus_stop
FROM rail_stations r CROSS JOIN bus_stops b
WHERE hav_m(r.lat, r.lon, b.lat, b.lon) <= 400;

CREATE OR REPLACE TABLE rail_feeders AS
WITH bus AS (
    SELECT f.station_id,
           COUNT(DISTINCT v.route_id) AS bus_routes,
           COUNT(DISTINCT f.bus_stop) AS bus_stops,
           COUNT(DISTINCT CASE WHEN v.minute_of_day BETWEEN 420 AND 599 THEN v.trip_id END) / 3.0 AS bus_peak_trips_hr,
           COUNT(DISTINCT CASE WHEN v.minute_of_day BETWEEN 1200 AND 1439 THEN v.trip_id END) / 4.0 AS bus_eve_trips_hr
    FROM rail_feed_stops f
    JOIN stop_visits v
      ON v.day_type = 'weekday' AND v.mode = 'bus' AND v.station_id = f.bus_stop
    GROUP BY f.station_id
)
SELECT r.stop_id AS station_id, r.stop_name,
       COALESCE(b.bus_stops, 0) AS bus_stops,
       COALESCE(b.bus_routes, 0) AS bus_routes,
       ROUND(COALESCE(b.bus_peak_trips_hr, 0), 1) AS bus_peak_trips_hr,
       ROUND(COALESCE(b.bus_eve_trips_hr, 0), 1) AS bus_eve_trips_hr,
       ROUND(m.peak_trips_per_hr, 1) AS rail_peak_trips_hr,
       ROUND(m.evening_trips_per_hr, 1) AS rail_eve_trips_hr
FROM rail_stations r
JOIN station_metrics m ON m.mode = 'rail' AND m.day_type = 'weekday' AND m.station_id = r.stop_id
LEFT JOIN bus b ON b.station_id = r.stop_id;

SELECT COUNT(*) AS stations FROM rail_feeders;
