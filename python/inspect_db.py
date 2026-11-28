import duckdb

con = duckdb.connect("data/transit.duckdb")
con.sql("""
    SELECT table_name, string_agg(column_name, ', ') AS columns
    FROM information_schema.columns
    WHERE table_schema = 'main'
    GROUP BY 1
    ORDER BY 1
""").show(max_width=250)
