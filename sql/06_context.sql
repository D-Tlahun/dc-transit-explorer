SELECT ROUND(MEDIAN(people_per_peak_trip), 1) AS median_people_per_peak_trip,
       ROUND(quantile_cont(people_per_peak_trip, 0.9), 1) AS p90_people_per_peak_trip
FROM tract_gap
WHERE population >= 1500;
