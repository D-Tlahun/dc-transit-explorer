-- 01_views.sql
-- Clean building blocks for analysis.

-- One row per rail station (location_type 1 = station)
CREATE OR REPLACE VIEW rail_stations AS
SELECT stop_id, stop_name, stop_lat AS lat, stop_lon AS lon
FROM stops
WHERE mode = 'rail' AND location_type = '1';

-- One row per bus stop
CREATE OR REPLACE VIEW bus_stops AS
SELECT stop_id, stop_name, stop_lat AS lat, stop_lon AS lon
FROM stops
WHERE mode = 'bus';

-- Which bus routes serve which bus stops
CREATE OR REPLACE TABLE bus_stop_routes AS
SELECT DISTINCT st.stop_id, t.route_id
FROM stop_times st
JOIN trips t
  ON t.mode = st.mode AND t.trip_id = st.trip_id
WHERE st.mode = 'bus';

SELECT
  (SELECT COUNT(*) FROM rail_stations)   AS rail_stations,
  (SELECT COUNT(*) FROM bus_stops)       AS bus_stops,
  (SELECT COUNT(*) FROM bus_stop_routes) AS bus_stop_route_pairs;
