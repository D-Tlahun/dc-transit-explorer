SELECT tract, population AS pop, median_income AS income, land_sqmi, pop_per_sqmi AS density,
       bus_stops_800m AS bus_stops, peak_trips_hr AS peak, nearest_rail_m AS rail_m, nearest_rail
FROM tract_gap
WHERE peak_trips_hr < 10
ORDER BY population DESC;
