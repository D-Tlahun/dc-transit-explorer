import csv
import io
import pathlib
import urllib.error
import urllib.request
import zipfile

import duckdb

out_dir = pathlib.Path("data/raw/census")
out_dir.mkdir(parents=True, exist_ok=True)

recs = None
for year in (2024, 2023, 2022):
    url = (f"https://www2.census.gov/geo/docs/maps-data/data/gazetteer/"
           f"{year}_Gazetteer/{year}_Gaz_tracts_national.zip")
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    try:
        raw = urllib.request.urlopen(req, timeout=120).read()
        print(f"{year}: downloaded {len(raw):,} bytes")
    except urllib.error.URLError as e:
        print(f"{year}: failed -> {e}")
        continue

    zf = zipfile.ZipFile(io.BytesIO(raw))
    (out_dir / f"{year}_Gaz_tracts_national.zip").write_bytes(raw)
    text = zf.read(zf.namelist()[0]).decode("utf-8-sig", errors="replace")
    reader = csv.reader(io.StringIO(text), delimiter="\t")
    header = [h.strip() for h in next(reader)]
    ix = {h: i for i, h in enumerate(header)}
    recs = [
        (r[ix["GEOID"]].strip(),
         float(r[ix["INTPTLAT"]]),
         float(r[ix["INTPTLONG"]]),
         float(r[ix["ALAND_SQMI"]]))
        for r in reader
        if len(r) > ix["INTPTLONG"] and r[ix["GEOID"]].strip().startswith("11")
    ]
    print(f"Using {year} Gazetteer: {len(recs)} DC tracts")
    break

if not recs:
    raise SystemExit("Could not get the Gazetteer file. Paste the messages above into the chat.")

con = duckdb.connect("data/transit.duckdb")
con.sql("""CREATE OR REPLACE TABLE tract_centroids (
    geoid VARCHAR, lat DOUBLE, lon DOUBLE, land_sqmi DOUBLE)""")
con.executemany("INSERT INTO tract_centroids VALUES (?, ?, ?, ?)", recs)

con.sql("""
    SELECT COUNT(*) AS census_tracts,
           COUNT(c.geoid) AS with_centroid,
           COUNT(*) - COUNT(c.geoid) AS missing_centroid,
           ROUND(MIN(c.lat), 3) AS min_lat, ROUND(MAX(c.lat), 3) AS max_lat,
           ROUND(MIN(c.lon), 3) AS min_lon, ROUND(MAX(c.lon), 3) AS max_lon
    FROM census_tracts t
    LEFT JOIN tract_centroids c USING (geoid)
""").show(max_width=200)
