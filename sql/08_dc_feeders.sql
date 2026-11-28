CREATE OR REPLACE MACRO hav_m(lat1, lon1, lat2, lon2) AS
    2 * 6371000 * asin(sqrt(
        pow(sin(radians(lat2 - lat1) / 2), 2) +
        cos(radians(lat1)) * cos(radians(lat2)) * pow(sin(radians(lon2 - lon1) / 2), 2)));

CREATE OR REPLACE TABLE rail_feeders_dc AS
WITH d AS (
    SELECT r.stop_id AS station_id,
           MIN(hav_m(r.lat, r.lon, c.lat, c.lon)) AS nearest_dc_tract_m
    FROM rail_stations r CROSS JOIN tract_centroids c
    GROUP BY r.stop_id
)
SELECT f.*, ROUND(d.nearest_dc_tract_m, 0) AS dc_tract_m
FROM rail_feeders f
JOIN d USING (station_id)
WHERE d.nearest_dc_tract_m <= 1500;

SELECT COUNT(*) AS dc_area_stations FROM rail_feeders_dc;
