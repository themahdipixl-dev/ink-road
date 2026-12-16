# Progress

| Stage | Title | Status | Date |
|---|---|---|---|
| 0 | Project setup | done, needs local run test | 2026-12-15 |
| 1 | Base autoloads | done | 2026-12-15 |
| 2 | Map drawing, camera | done | 2026-12-15 |
| 3 | Road building | done, needs device test | 2026-12-16 |
| 4 | Caravans, pathfinding | done, needs device test | 2026-12-16 |
| 5 | Production, orders, delivery | done, needs device test | 2026-12-16 |
| 6 | Goals, win/lose, HUD | done, needs device test | 2026-12-16 |
| 7 | Level JSON + 10 levels | done, needs device test | 2026-12-16 |
| 8 | Menus, scene flow | done, not run (no test requested) | 2026-12-16 |
| 9 | Coins, full save | done, headless tests pass | 2026-12-16 |
| 10 | Meta layer, offline income | done, not run (no test requested) | 2026-12-16 |
| 11 | Daily mission, generator | done, not run (no test requested) | 2026-12-16 |
| 12 | Juice | done, not run (no test requested) | 2026-12-16 |
| 13 | Tutorial | todo | |
| 14 | Localization, RTL | todo | |
| 15 | Ads, IAP | todo | |
| 16 | Analytics, settings, balance | todo | |
| 17 | Android export, release | todo | |
| 18 | Live ops | todo | |

## Notes
- Stage 0: Godot 4.8 stable (released 2026-12-10). Godot creates `*.uid` files on first open; commit them.
- Stage 1: tested headless on Godot 4.8 (Linux). A corrupt save loads as defaults and is overwritten on the next change; backup and migration belong to stage 9.
- Stage 2: committed straight to `main` (user request). Headless Godot 4.8 run has no errors; camera pan, pan-blocked-on-city, wheel zoom clamp and pinch checked with simulated input. `game.gd` parses `test_map.json` itself; stage 7 moves this into `level_loader.gd`. The main scene is still `boot.tscn`: run `scenes/game.tscn` with F6. Consumer icons fit up to 2 goods per city.
- Stage 3: committed straight to `main` (user request). Cost is `ceil(length x road_cost_per_unit)`, refund rounds down. `preset_roads` is not loaded yet (stage 7). `ui/budget_label.gd` is temporary until the stage 6 HUD. Test: `tools/test_roads.tscn`.
- Stage 4: committed straight to `main` (user request). `core/test_shuttle.gd` is temporary (route `test_route` in `test_map.json`); stage 5 dispatch replaces it. Removing the road a caravan is on sends it back to the last node. Test: `tools/test_caravan.tscn`.
- Stage 5: committed straight to `main` (user request). `core/test_shuttle.gd` removed; `test_caravan` now tests `Caravan` directly. Level JSON got optional `caravan_count` (test map uses 2). Consumers show `delivered/needed` per good under the city. Known limit: a loaded caravan whose consumer became unreachable waits instead of picking another consumer. Test: `tools/test_economy.tscn`.
- Stage 6: branch `stage-6` + PR. All 5 tests pass headless on 4.8. `ui/budget_label.gd` removed. HUD/popup text is temporary English (stage 14). Next and Menu are disabled until stage 8. Coins are granted on every win, replays included (stage 9 decides). The test map saves stars under level id 0. Test: `tools/test_level.tscn`.
- Stage 7: branch `stage-7` + PR. `LevelLoader` + `goods.json` + 10 levels; all pass `tools/test_levels.tscn` with 3 stars. Start level is `Constants.START_LEVEL` or `-- --level=N` until the stage 8 menus. Preset roads are free (cost 0) and permanent. Star thresholds allow about 20 s or more for drawing roads; tune after device play.
- Stage 8: committed straight to `main` (user request); no test run was requested, so nothing was executed. Main scene is still `boot.tscn` (0.8 s) -> main menu. New autoload `SceneManager`. 9 new files (over the ~8 guideline: three screens each need a `.tscn`). Settings toggles only store values; audio/haptics read them in later stages. Menu texts are temporary English (stage 14); no font file yet, theme uses the engine default font. Escape acts like Android back (main menu quits). The HUD has no menu button; back leaves a level for level select. Raise `Constants.LEVEL_COUNT` when levels are added.
- Stage 9: branch `stage-9` + PR. All 6 headless tests pass on 4.8, plus a one-off check of `reset_progress` and the settings scene. Coin rule (`RewardCalc`): first win = stars x 10 + 20; later win with more stars = new stars x 10; replay without improvement = 5 (`COINS_REPLAY`). Save: backup `.bak` of the last valid save, corrupt main falls back to the backup and is kept as `.corrupt`; `SaveMigration` upgrades by version and sanitizes values. Debug-only (`OS.is_debug_build()`) two-tap reset button in Settings keeps the settings. `tools/test_save.tscn` now uses a temp file only (no more "run twice"). The main menu already showed coins; it reads them on open, so no live update is needed yet.
- Stage 10: committed to `main` (user request); nothing was executed. Trading posts, upgrades, offline income with mock x2 ad. UI text is temporary English. Economy from the registry (1 coin/s, 8 h cap = 28800 coins for a 200-coin post) is very generous: tune in stage 16. Setting the clock forward still pays (up to the cap). No save test added for version 2.
- Stage 11: committed to `main` (user request); nothing was executed, so the code is unparsed and `tools/test_generator.tscn` has not been run: run it first. 8 new files plus 13 changed (over the ~8 guideline). `LevelGenerator` (seed + tier from `data/generator.json`, 5 tiers) fits budget, time and star thresholds to the reference solution of `LevelSolver` (MST roads, pessimistic time estimate); every level is verified before it is returned. Daily mission: tier by weekday (`Constants.DAILY_DIFFICULTY`), streak, reward once per day. Weekly map: tier 5, once per week. Generated levels have ids -1 / -2, a `special` key, and never store stars. New screen `daily` (main menu button "Daily"). Save version 3 (`daily.weekly_week`). Limits: the date is the device's local date, so moving the clock forward gives a new daily mission (same class of issue as stage 10); the time estimate is analytic, not a full simulation, so tune `time_slack` in `data/generator.json` after device play; texts are temporary English (stage 14); generated levels use no preset roads.
- Stage 12: committed to `main` (user request); nothing was executed, so the code is unparsed: run `godot --headless --path . --quit` first. 7 new files plus 5 changed (over the ~8 guideline). No audio files: sounds and the music pad are synthesized in code (`SfxSynth`) from `data/juice.json`, so there is no licensing issue; the music is built on a worker thread right after start and begins when ready. `AudioService` loads before `GameState`, so it reads settings only after startup (`_start` is deferred). Every `BaseButton` clicks (hooked through `node_added`). Settings emits the new `setting_changed(key, value)` so music reacts at once. `Haptics.pulse(event)` needs the VIBRATE permission in the Android export (stage 17). Roads (presets too) grow out of their first node in 0.25 s; the shake moves `Camera2D.offset`; effect nodes are capped (`max_nodes`). Limits: effects are in world space, so they scale with zoom; removing a road has sound and haptics but no particles (the signal has no position); frame rate is not measured yet; tune all numbers in `data/juice.json` after device play.
