SELECT COUNT(*) AS stations,
       COUNT(*) FILTER (WHERE bus_routes = 0) AS no_bus_within_400m,
       COUNT(*) FILTER (WHERE bus_peak_trips_hr < 10) AS under_10_bus_trips_hr,
       ROUND(MEDIAN(bus_routes), 1) AS median_bus_routes,
       ROUND(MEDIAN(bus_peak_trips_hr), 1) AS median_bus_peak_trips_hr,
       ROUND(MEDIAN(bus_eve_trips_hr), 1) AS median_bus_eve_trips_hr
FROM rail_feeders_dc;
