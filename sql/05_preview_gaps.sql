SELECT tract, population AS pop, median_income AS income, bus_stops_800m AS bus_stops,
       peak_tph, evening_tph, nearest_rail_m AS rail_m, nearest_rail, people_per_peak_tph AS ppl_per_tph
FROM tract_access
WHERE population >= 1500
ORDER BY people_per_peak_tph DESC NULLS FIRST
LIMIT 15;
