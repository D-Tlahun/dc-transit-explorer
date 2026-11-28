-- Step 3c: station service metrics for the three representative days.
-- Requires service_dates and rep_dates from 03_service_dates.sql.

CREATE OR REPLACE TABLE stop_visits AS
WITH raw AS (
    SELECT r.day_type,
           st.mode,
           CASE WHEN st.mode = 'rail'
                THEN COALESCE(NULLIF(s.parent_station, ''), st.stop_id)
                ELSE st.stop_id END AS station_id,
           st.trip_id,
           t.route_id,
           TRY_CAST(split_part(TRIM(CAST(st.arrival_time AS VARCHAR)), ':', 1) AS INTEGER) * 60
             + TRY_CAST(split_part(TRIM(CAST(st.arrival_time AS VARCHAR)), ':', 2) AS INTEGER) AS minute_of_day
    FROM rep_dates r
    JOIN service_dates sd ON sd.service_date = r.service_date
    JOIN trips t ON t.mode = sd.mode AND t.service_id = sd.service_id
    JOIN stop_times st ON st.mode = t.mode AND st.trip_id = t.trip_id
    LEFT JOIN stops s ON s.mode = st.mode AND s.stop_id = st.stop_id
)
SELECT DISTINCT day_type, mode, station_id, trip_id, route_id, minute_of_day
FROM raw
WHERE minute_of_day IS NOT NULL;

CREATE OR REPLACE TABLE station_hourly AS
SELECT day_type, mode, station_id,
       minute_of_day // 60 AS service_hour,
       COUNT(DISTINCT trip_id) AS trips
FROM stop_visits
GROUP BY ALL;

CREATE OR REPLACE TABLE station_metrics AS
SELECT day_type, mode, station_id,
       COUNT(DISTINCT trip_id) AS trips,
       COUNT(DISTINCT route_id) AS routes_served,
       MIN(minute_of_day) AS first_min,
       MAX(minute_of_day) AS last_min,
       ROUND((MAX(minute_of_day) - MIN(minute_of_day))
             / NULLIF(COUNT(DISTINCT trip_id) - 1, 0), 1) AS avg_headway_min,
       ROUND(COUNT(DISTINCT CASE WHEN minute_of_day BETWEEN 420 AND 599 THEN trip_id END) / 3.0, 1) AS peak_trips_per_hr,
       ROUND(COUNT(DISTINCT CASE WHEN minute_of_day BETWEEN 1200 AND 1439 THEN trip_id END) / 4.0, 1) AS evening_trips_per_hr
FROM stop_visits
GROUP BY ALL;

CREATE OR REPLACE VIEW station_summary AS
SELECT m.mode, m.station_id, s.stop_name,
       MAX(CASE WHEN m.day_type = 'weekday' THEN m.routes_served END) AS routes_served,
       MAX(CASE WHEN m.day_type = 'weekday' THEN m.trips END) AS wkday_trips,
       MAX(CASE WHEN m.day_type = 'weekday' THEN m.avg_headway_min END) AS wkday_headway_min,
       MAX(CASE WHEN m.day_type = 'weekday' THEN m.peak_trips_per_hr END) AS wkday_peak_tph,
       MAX(CASE WHEN m.day_type = 'weekday' THEN m.evening_trips_per_hr END) AS wkday_evening_tph,
       MAX(CASE WHEN m.day_type = 'saturday' THEN m.trips END) AS sat_trips,
       MAX(CASE WHEN m.day_type = 'sunday' THEN m.trips END) AS sun_trips
FROM station_metrics m
JOIN stops s ON s.mode = m.mode AND s.stop_id = m.station_id
GROUP BY ALL;

SELECT mode, day_type,
       COUNT(*) AS stations_with_service,
       ROUND(MEDIAN(trips), 0) AS median_daily_trips,
       ROUND(MEDIAN(avg_headway_min), 1) AS median_headway_min
FROM station_metrics
GROUP BY ALL
ORDER BY mode, day_type;
