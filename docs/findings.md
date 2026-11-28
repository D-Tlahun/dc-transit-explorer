# Findings

Data: WMATA GTFS static feeds (bus and rail). Representative days: Tue 2026-12-08, Sat 2026-12-12, Sun 2026-12-13.
Metric: scheduled trips per hour, averaged across all bus stops or rail stations (rail counts both directions combined).

## 1. Service drops sharply after the evening peak; weekends are flatter than expected

- Bus falls from 4.7 trips/hr at the 6pm peak to 2.5 by 10pm (-47%) and 2.0 by 11pm (-57%).
- Rail falls from 26.8 trips/hr at the 5pm peak to 17.7 by 10pm (-34%) and 15.5 by 11pm (-42%).
- Weekend bus midday service (3.6-3.7) equals weekday midday (3.7). Weekend rail midday is 20.4 vs 22.4 on weekdays (-9%). The weekend loss is mostly the weekday peak, which neither mode runs.
- Median daily trips per stop fall 12-14% on weekends for bus and 7-14% for rail.
- Rail opens an hour later on weekends (about 6am vs 5am). Saturday rail runs until about 2am, while weekday and Sunday service ends shortly after midnight.

Caveat: this is scheduled service, not on-time performance, and system-wide averages hide differences between neighborhoods.

## 2. Low-income tracts with sparse bus service and no nearby rail

Method: for each of DC's 206 census tracts, I counted distinct weekday trips (peak 7-10am, evening 8pm-midnight) at every bus stop and rail station within 800 m (about a 10-minute walk) of the tract center, using ACS 2024 5-year population and median household income.

- The typical tract sees 68 trips per hour at the peak and 46 in the evening (-32%).
- 109 of 206 tracts (53% of residents) have no rail station within 800 m of the tract center.
- Among tracts below the median income with at least 1,500 residents, the largest gaps are tract 109 (income $35,457; 3,458 residents; 2 bus stops and 8 peak trips/hr; nearest station 2.6 km away), tract 96.01 ($40,987; 2,288 residents; 6 peak trips/hr), tract 111 ($80,536; 5,028 residents; 13.7 trips/hr) and tract 90 ($70,909; 3,776 residents; 18.3 trips/hr; nearest station 2.3 km away).
- Dense tracts such as 77.03 (7,078 residents, 18,010 per sq mi) have 44 bus stops nearby but only about 39 trips per hour at the peak: the stops exist, the frequency does not.

Caveats: distances are straight-line from the tract center. The 800 m circle covers about 0.78 sq mi, so larger tracts (13.01, 15, 73.01) can show zero service even when stops exist near their edges. Scheduled service only. TODO: add neighborhood names after checking the tract map.
