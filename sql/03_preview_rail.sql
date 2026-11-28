SELECT stop_name, routes_served, wkday_trips, wkday_headway_min,
       wkday_peak_tph, wkday_evening_tph, sat_trips, sun_trips
FROM station_summary
WHERE mode = 'rail'
ORDER BY wkday_trips DESC
LIMIT 12;
