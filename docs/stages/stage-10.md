# Stage 10: meta layer, upgrades, offline income
- `ui/meta_map.gd`: trading posts with price and income.
- `data/upgrades.json` + UI (speed, capacity, road discount) with real effect on levels.
- Offline income from `last_seen_unix` (8h cap), popup with x2-by-ad button (mock).
- Clock-change defense: at least ignore negative time and cap.

Accept: reopen after minutes: income correct; upgrades take effect.
