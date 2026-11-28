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
