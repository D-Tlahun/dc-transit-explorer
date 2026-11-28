import json
import os
import pathlib
import urllib.error
import urllib.request

import duckdb

KEY = os.environ.get("CENSUS_KEY")
if not KEY:
    raise SystemExit('CENSUS_KEY is not set. In PowerShell run: $env:CENSUS_KEY = "your-key"')

BASE = "https://api.census.gov/data/{year}/acs/acs5"
QUERY = "?get=NAME,B01003_001E,B19013_001E&for=tract:*&in=state:11&in=county:001&key=" + KEY

out_dir = pathlib.Path("data/raw/census")
out_dir.mkdir(parents=True, exist_ok=True)

rows = None
for year in (2024, 2023):
    url = BASE.format(year=year) + QUERY
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0", "Accept": "application/json"})
    try:
        resp = urllib.request.urlopen(req, timeout=60)
        raw = resp.read()
        print(f"{year}: HTTP {resp.status}, {len(raw)} bytes")
    except urllib.error.HTTPError as e:
        print(f"{year}: HTTP {e.code} -> {e.read()[:300]!r}")
        continue
    try:
        rows = json.loads(raw)
        (out_dir / f"acs5_{year}_dc_tracts.json").write_bytes(raw)
        print(f"Using ACS {year} 5-year estimates")
        break
    except json.JSONDecodeError:
        print(f"{year}: not JSON. First 200 characters of reply:\n{raw[:200]!r}")

if rows is None:
    raise SystemExit("Could not get Census data. Paste the messages above into the chat (without your key).")

header, data = rows[0], rows[1:]
ix = {h: i for i, h in enumerate(header)}


def num(v):
    if v in (None, ""):
        return None
    n = int(float(v))
    return None if n < 0 else n  # Census uses large negative numbers for "no data"


recs = [
    (r[ix["state"]] + r[ix["county"]] + r[ix["tract"]],
     r[ix["NAME"]],
     num(r[ix["B01003_001E"]]),
     num(r[ix["B19013_001E"]]))
    for r in data
]

con = duckdb.connect("data/transit.duckdb")
con.sql("""CREATE OR REPLACE TABLE census_tracts (
    geoid VARCHAR, tract_name VARCHAR, population INTEGER, median_income INTEGER)""")
con.executemany("INSERT INTO census_tracts VALUES (?, ?, ?, ?)", recs)

con.sql("""
    SELECT COUNT(*) AS tracts,
           SUM(population) AS total_population,
           COUNT(*) FILTER (WHERE median_income IS NULL) AS tracts_missing_income,
           MIN(population) AS min_pop,
           MAX(population) AS max_pop
    FROM census_tracts
""").show(max_width=200)
con.sql("SELECT * FROM census_tracts ORDER BY population DESC LIMIT 5").show(max_width=200)
