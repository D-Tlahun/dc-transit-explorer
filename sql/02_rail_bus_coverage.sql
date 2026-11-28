-- 02_rail_bus_coverage.sql
-- For each rail station: how many bus stops and distinct bus routes
-- are within 400 m (straight-line, haversine distance)?

CREATE OR REPLACE TABLE rail_bus_coverage AS
WITH pairs AS (
  SELECT
    r.stop_id   AS station_id,
    r.stop_name AS station_name,
    b.stop_id   AS bus_stop_id,
    2 * 6371000 * asin(sqrt(
        pow(sin(radians(b.lat - r.lat) / 2), 2)
      + cos(radians(r.lat)) * cos(radians(b.lat))
        * pow(sin(radians(b.lon - r.lon) / 2), 2)
    )) AS dist_m
  FROM rail_stations r
  CROSS JOIN bus_stops b
),
nearby AS (
  SELECT * FROM pairs WHERE dist_m <= 400
)
SELECT
  r.stop_id   AS station_id,
  r.stop_name AS station_name,
  r.lat,
  r.lon,
  COUNT(DISTINCT n.bus_stop_id) AS bus_stops_within_400m,
  COUNT(DISTINCT sr.route_id)   AS bus_routes_within_400m
FROM rail_stations r
LEFT JOIN nearby n ON n.station_id = r.stop_id
LEFT JOIN bus_stop_routes sr ON sr.stop_id = n.bus_stop_id
GROUP BY ALL;

SELECT station_name, bus_stops_within_400m, bus_routes_within_400m
FROM rail_bus_coverage
ORDER BY bus_routes_within_400m DESC, bus_stops_within_400m DESC
LIMIT 15;
