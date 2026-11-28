-- Expands calendar + calendar_dates into one row per (mode, service_id, date),
-- then defines the representative dates used for weekday / Saturday / Sunday metrics.

CREATE OR REPLACE TABLE service_dates AS
WITH cal_days AS (
    SELECT service_id, monday, tuesday, wednesday, thursday, friday, saturday, sunday,
           CAST(unnest(generate_series(
               strptime(start_date, '%Y%m%d'),
               strptime(end_date, '%Y%m%d'),
               INTERVAL 1 DAY)) AS DATE) AS service_date
    FROM calendar
),
bus_regular AS (
    SELECT 'bus' AS mode, service_id, service_date
    FROM cal_days
    WHERE CASE isodow(service_date)
              WHEN 1 THEN monday WHEN 2 THEN tuesday WHEN 3 THEN wednesday
              WHEN 4 THEN thursday WHEN 5 THEN friday WHEN 6 THEN saturday
              ELSE sunday END = '1'
),
added AS (
    SELECT mode, service_id, CAST(strptime("date", '%Y%m%d') AS DATE) AS service_date
    FROM calendar_dates
    WHERE exception_type = '1'
),
removed AS (
    SELECT mode, service_id, CAST(strptime("date", '%Y%m%d') AS DATE) AS service_date
    FROM calendar_dates
    WHERE exception_type = '2'
),
combined AS (
    SELECT * FROM bus_regular
    UNION
    SELECT * FROM added
)
SELECT c.*
FROM combined c
LEFT JOIN removed r
  ON r.mode = c.mode AND r.service_id = c.service_id AND r.service_date = c.service_date
WHERE r.service_id IS NULL;

CREATE OR REPLACE TABLE rep_dates AS
SELECT * FROM (VALUES
    ('weekday',  DATE '2026-12-08'),
    ('saturday', DATE '2026-12-12'),
    ('sunday',   DATE '2026-12-13')
) AS t(day_type, service_date);

SELECT r.day_type, r.service_date, sd.mode,
       COUNT(*) AS active_services,
       string_agg(sd.service_id, ', ' ORDER BY sd.service_id) AS services,
       SUM(t.trips) AS scheduled_trips
FROM rep_dates r
JOIN service_dates sd ON sd.service_date = r.service_date
JOIN (SELECT mode, service_id, COUNT(*) AS trips FROM trips GROUP BY mode, service_id) t
  ON t.mode = sd.mode AND t.service_id = sd.service_id
GROUP BY r.day_type, r.service_date, sd.mode
ORDER BY sd.mode, r.service_date;
