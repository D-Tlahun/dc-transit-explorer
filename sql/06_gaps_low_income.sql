SELECT tract, population AS pop, median_income AS income, bus_stops_800m AS bus_stops,
       peak_trips_hr AS peak, eve_trips_hr AS eve, nearest_rail_m AS rail_m, nearest_rail,
       pop_per_sqmi AS density, people_per_peak_trip AS ppl_per_trip
FROM tract_gap
WHERE population >= 1500
  AND median_income < (SELECT MEDIAN(median_income) FROM census_tracts)
ORDER BY people_per_peak_trip DESC NULLS FIRST
LIMIT 15;
