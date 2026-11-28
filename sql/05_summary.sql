SELECT COUNT(*) AS tracts,
       SUM(population) AS total_pop,
       COUNT(*) FILTER (WHERE rail_stations_800m = 0) AS tracts_no_rail_800m,
       ROUND(100.0 * SUM(population) FILTER (WHERE rail_stations_800m = 0) / SUM(population), 1) AS pct_pop_no_rail_800m,
       COUNT(*) FILTER (WHERE peak_tph = 0) AS tracts_no_service_800m,
       ROUND(MEDIAN(peak_tph), 1) AS median_peak_tph,
       ROUND(MEDIAN(evening_tph), 1) AS median_evening_tph
FROM tract_access;
