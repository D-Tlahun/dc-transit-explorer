SELECT stop_name, dc_tract_m, bus_stops, bus_routes, bus_peak_trips_hr AS bus_peak,
       bus_eve_trips_hr AS bus_eve, rail_peak_trips_hr AS rail_peak
FROM rail_feeders_dc
ORDER BY bus_peak_trips_hr ASC, rail_peak_trips_hr DESC
LIMIT 12;
