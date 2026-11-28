WITH n AS (
    SELECT mode, day_type, COUNT(*) AS stations
    FROM station_metrics
    GROUP BY ALL
),
h AS (
    SELECT mode, day_type, service_hour, SUM(trips) AS trips
    FROM station_hourly
    GROUP BY ALL
)
SELECT h.service_hour AS hr,
       ROUND(MAX(CASE WHEN h.mode = 'bus'  AND h.day_type = 'weekday'  THEN h.trips * 1.0 / n.stations END), 1) AS bus_wkday,
       ROUND(MAX(CASE WHEN h.mode = 'bus'  AND h.day_type = 'saturday' THEN h.trips * 1.0 / n.stations END), 1) AS bus_sat,
       ROUND(MAX(CASE WHEN h.mode = 'bus'  AND h.day_type = 'sunday'   THEN h.trips * 1.0 / n.stations END), 1) AS bus_sun,
       ROUND(MAX(CASE WHEN h.mode = 'rail' AND h.day_type = 'weekday'  THEN h.trips * 1.0 / n.stations END), 1) AS rail_wkday,
       ROUND(MAX(CASE WHEN h.mode = 'rail' AND h.day_type = 'saturday' THEN h.trips * 1.0 / n.stations END), 1) AS rail_sat,
       ROUND(MAX(CASE WHEN h.mode = 'rail' AND h.day_type = 'sunday'   THEN h.trips * 1.0 / n.stations END), 1) AS rail_sun
FROM h
JOIN n ON n.mode = h.mode AND n.day_type = h.day_type
GROUP BY h.service_hour
ORDER BY h.service_hour;
