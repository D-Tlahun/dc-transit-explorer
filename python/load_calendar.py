import duckdb

RAW = "data/raw"
con = duckdb.connect("data/transit.duckdb")


def csv(mode, name):
    return f"read_csv('{RAW}/{mode}/{name}.txt', header=true, all_varchar=true)"


con.sql("DROP TABLE IF EXISTS calendar")
con.sql("DROP TABLE IF EXISTS calendar_dates")

# calendar.txt exists for bus only
con.sql(f"CREATE TABLE calendar AS SELECT 'bus' AS mode, * FROM {csv('bus', 'calendar')}")

con.sql(
    "CREATE TABLE calendar_dates AS "
    f"SELECT 'bus' AS mode, service_id, date, exception_type FROM {csv('bus', 'calendar_dates')} "
    "UNION ALL "
    f"SELECT 'rail' AS mode, service_id, date, exception_type FROM {csv('rail', 'calendar_dates')}"
)

print("\n=== calendar (bus only; rail has no calendar.txt) ===")
con.sql("SELECT * FROM calendar ORDER BY service_id").show(max_width=250)

print("\n=== calendar_dates summary ===")
con.sql("""
    SELECT mode, service_id, exception_type, COUNT(*) AS n_dates,
           MIN(date) AS first_date, MAX(date) AS last_date
    FROM calendar_dates
    GROUP BY ALL
    ORDER BY 1, 2, 3
""").show(max_rows=60, max_width=250)

print("\n=== trips per service_id ===")
con.sql("""
    SELECT mode, service_id, COUNT(*) AS trips
    FROM trips
    GROUP BY ALL
    ORDER BY 1, trips DESC
""").show(max_rows=60, max_width=250)
