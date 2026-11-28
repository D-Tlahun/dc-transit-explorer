SELECT COUNT(*) AS tracts,
       ROUND(MEDIAN(peak_trips_hr), 1) AS median_peak_trips_hr,
       ROUND(MEDIAN(eve_trips_hr), 1) AS median_eve_trips_hr,
       ROUND(100.0 * (1 - MEDIAN(eve_trips_hr) / MEDIAN(peak_trips_hr)), 0) AS pct_drop_median,
       COUNT(*) FILTER (WHERE peak_trips_hr = 0) AS tracts_no_service,
       COUNT(*) FILTER (WHERE bus_stops_800m = 0) AS tracts_no_bus_stop
FROM tract_gap;
