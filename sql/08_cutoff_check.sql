WITH d AS (
    SELECT r.stop_id, r.stop_name,
           ROUND(MIN(2 * 6371000 * asin(sqrt(
               pow(sin(radians(c.lat - r.lat) / 2), 2) +
               cos(radians(r.lat)) * cos(radians(c.lat)) * pow(sin(radians(c.lon - r.lon) / 2), 2)))), 0) AS dc_tract_m
    FROM rail_stations r CROSS JOIN tract_centroids c
    GROUP BY r.stop_id, r.stop_name
)
SELECT stop_name, dc_tract_m,
       CASE WHEN dc_tract_m <= 1500 THEN 'included' ELSE 'excluded' END AS status
FROM d
WHERE dc_tract_m BETWEEN 1000 AND 3000
ORDER BY dc_tract_m;
