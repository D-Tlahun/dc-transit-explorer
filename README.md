# DC Transit Service Explorer

Which parts of Washington, DC get strong bus and rail service, and which don't? This project builds station-level service metrics from WMATA's GTFS schedule feeds, joins them to Census tract population and income, and looks at evening and weekend drop-off, neighborhood service gaps, and how well buses feed rail stations.

**Stack:** Python, DuckDB (SQL), Census ACS API. Built for loading into Palantir Foundry (ontology, Contour, Workshop).

## Findings

Full write-up with methods and caveats: [docs/findings.md](docs/findings.md)

1. **Service drops sharply after the evening peak.** Bus falls 47% from the 6pm peak to 10pm and rail 34% from the 5pm peak. Weekend midday bus service matches weekdays; the weekend loss is mostly the missing peaks.
2. **Low-income tracts with sparse bus service and no nearby rail.** The median tract has 68 peak trips/hr within 800 m. Tract 109 (median income $35,457) has 8 and the nearest station is 2.6 km away. 53% of DC residents live in tracts with no rail station within 800 m of the tract center.
3. **Metrobus feeds DC-area rail stations unevenly.** L'Enfant Plaza has the most rail service of any station but only 16.7 bus trips/hr within 400 m; Metro Center has 135.

## Data

- WMATA GTFS static feeds (bus and rail), downloaded from the WMATA developer portal (free API key)
- Census ACS 5-year estimates (population, median household income) by tract, via the Census API (free key)
- Census Gazetteer tract centroids

Representative days: Tue 2026-12-08, Sat 2026-12-12, Sun 2026-12-13.

## Reproduce (Windows PowerShell)

```powershell
pip install duckdb

# 1. Download GTFS (needs a WMATA API key in $env:WMATA_KEY), unzip into data\raw\bus and data\raw\rail
Invoke-WebRequest -Uri "https://api.wmata.com/gtfs/bus-gtfs-static.zip" -Headers @{api_key=$env:WMATA_KEY} -OutFile data\raw\bus\bus-gtfs-static.zip
Invoke-WebRequest -Uri "https://api.wmata.com/gtfs/rail-gtfs-static.zip" -Headers @{api_key=$env:WMATA_KEY} -OutFile data\raw\rail\rail-gtfs-static.zip
Expand-Archive data\raw\bus\bus-gtfs-static.zip -DestinationPath data\raw\bus -Force
Expand-Archive data\raw\rail\rail-gtfs-static.zip -DestinationPath data\raw\rail -Force

# 2. Load and build (needs a Census API key in $env:CENSUS_KEY for load_census.py)
python python\load_gtfs.py
python python\load_calendar.py
python python\run_sql.py sql\01_views.sql
python python\run_sql.py sql\03_service_dates.sql
python python\run_sql.py sql\03_service_metrics.sql
python python\load_census.py
python python\load_tract_centroids.py
python python\run_sql.py sql\05_tract_access.sql
python python\run_sql.py sql\06_tract_service.sql
python python\run_sql.py sql\07_rail_feeders.sql
python python\run_sql.py sql\08_dc_feeders.sql

# 3. Export tables for Foundry / BI tools
python python\export_tables.py
python python\export_links.py
```

Processed outputs are committed in `data/processed/`. Raw GTFS files are not (re-download them with the commands above).

## Repo layout

- `python/` loaders, SQL runner, exports
- `sql/` numbered SQL steps (views, service dates, station metrics, tract access, rail feeders)
- `data/processed/` CSVs used in the dashboard
- `docs/findings.md` findings and caveats

## Caveats

- Scheduled service only, not real-time performance.
- Metrobus only: DC Circulator and suburban operators are not in the feed, so some stations look weaker than they feel to riders.
- Distances are straight-line from tract centers, not walking routes.
- Rail headways combine both directions.
