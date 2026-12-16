# Ink Road: project map

Godot 4.8, GDScript, Compatibility renderer, portrait 1080x1920. Repo `themahdipixl-dev/ink-road`. Chat with the user in Persian; code, comments and docs in English; Persian only in game text.

## Start of every chat
Read this file, `docs/PROGRESS.md`, `docs/STAGE16.md`, `docs/stages/stage-NN.md`, and only the needed part of `docs/REGISTRY.md`. If the previous stage is unfinished, say so and wait.

## Which file for which task
| Task | File |
|---|---|
| Colors, sizes, names, tuning numbers | `core/constants.gd` |
| Economy numbers (rewards, posts, upgrades, sim assumptions) | `data/economy.json`, `core/economy.gd` |
| Economy simulator | `tools/sim_economy.gd`, `tools/sim_economy.tscn` |
| Sound, music, particle, shake and haptic numbers; sound definitions | `data/juice.json`, `core/juice_config.gd` |
| Signals | `autoload/event_bus.gd` |
| Coins, stars, posts, upgrades, offline income, level progress, unlock, settings values, daily record and claim, debug reset | `autoload/game_state.gd` |
| Save load/write, backup, corrupt-file recovery, default save | `autoload/save_service.gd` |
| Save version upgrades, sanitizing loaded values | `core/save_migration.gd` |
| Post and upgrade prices, income, effects | `core/meta_catalog.gd` |
| Offline income math, clock defense | `core/idle_income.gd` |
| Trading post map | `ui/meta_map.gd`, `scenes/meta_map.tscn` |
| Upgrade shop | `ui/upgrades.gd`, `scenes/upgrades.tscn` |
| Offline income popup | `ui/offline_popup.gd` |
| Coin reward rules for a finished level | `core/reward_calc.gd` |
| Sound and music playback, event sounds, button click | `autoload/audio_service.gd` |
| Building sounds and music from data (synth) | `core/sfx_synth.gd` |
| Phone vibration | `core/haptics.gd` |
| Game-scene feedback (bursts, coin pops, shake, haptic triggers) | `core/juice.gd`, `core/fx_burst.gd`, `core/fx_coin_pop.gd` |
| Tutorial steps (texts, hand targets, advance rule), tuning numbers | `data/tutorial.json`, `core/tutorial_config.gd` |
| Tutorial flow (start rule, step advance, skip, finish) | `core/tutorial.gd` |
| Tutorial finger animation (tap, drag) | `core/tutorial_hand.gd` |
| Tutorial text banner and Skip button | `ui/tutorial_banner.gd` |
| Texts (every visible string), translations en/fa | `translations/strings.csv` |
| Language, `Loc.t/fmt/num/digits`, UI font, text direction | `core/loc.gd`, `tools/fetch_font.sh` (font download) |
| Event logging (local), D1/D7 return | `autoload/analytics.gd` |
| Privacy text and analytics toggle | `ui/privacy_panel.gd` |
| Scene change, fade, back button, global theme, startup language, menu battery saving | `autoload/scene_manager.gd` |
| Save robustness and reward test | `tools/test_save.gd`, `tools/test_save.tscn` |
| Boot screen | `ui/boot.gd`, `scenes/boot.tscn` |
| Main menu | `ui/main_menu.gd`, `scenes/main_menu.tscn` |
| Level select grid | `ui/level_select.gd`, `ui/level_button.gd`, `scenes/level_select.tscn` |
| Settings screen (toggles, language, digits, replay tutorial, privacy, contact, debug reset) | `ui/settings.gd`, `scenes/settings.tscn` |
| Daily mission / weekly map screen | `ui/daily_screen.gd`, `scenes/daily.tscn` |
| UI theme in code | `ui/theme_builder.gd` |
| Game scene root, wiring | `core/game.gd`, `scenes/game.tscn` |
| Level loading and validation, generated-level hand-over | `core/level_loader.gd` |
| Levels, goods, test map | `data/levels/level_NNN.json`, `data/goods.json`, `data/levels/test_map.json` |
| Seeded level generation, difficulty tiers, layout | `core/level_generator.gd`, `data/generator.json` |
| Reference roads, cost, time estimate, solvability check of generated levels | `core/level_solver.gd` |
| Dates, seeds, streak, daily/weekly rewards and levels | `core/daily_mission.gd` |
| All-levels solvability test | `tools/test_levels.gd`, `tools/test_levels.tscn`, `tools/level_solutions.json` |
| Generator test (100 seeds per tier, daily rules, play) | `tools/test_generator.gd`, `tools/test_generator.tscn` |
| Drawing a map node, hit test, order progress text | `core/city.gd` |
| Good icons and shapes | `core/goods.gd`, `core/shape_draw.gd` |
| Road rules, drag, long-press removal, budget | `core/road_builder.gd` |
| Road graph data | `core/map_graph.gd` |
| Road drawing (grow animation) and drag-preview drawing | `core/road.gd`, `core/road_preview.gd` |
| Shortest path | `core/path_finder.gd` |
| Caravan movement, load, drawing | `core/caravan.gd` |
| Producer output queue | `core/output_queue.gd` |
| Consumer orders, reservations | `core/order_book.gd` |
| Dispatch, loading, delivery | `core/dispatcher.gd` |
| Caravan test | `tools/test_caravan.gd`, `tools/test_caravan.tscn` |
| Economy test | `tools/test_economy.gd`, `tools/test_economy.tscn` |
| Timer, goals, stars, win/lose, reward choice | `core/level_runner.gd` |
| Out-of-budget lose check | `core/reach_check.gd` |
| HUD, goal entry | `ui/hud.gd`, `ui/goal_item.gd` |
| Win/lose popup, next/retry/menu, stars | `ui/result_popup.gd`, `ui/star_row.gd` |
| Shared button/label/box style, menu buttons | `ui/ui_factory.gd` |
| Level test | `tools/test_level.gd`, `tools/test_level.tscn` |
| Road test | `tools/test_roads.gd`, `tools/test_roads.tscn` |
| Pan, pinch zoom, wheel zoom | `core/map_camera.gd` |
| Project settings, autoload order, input emulation, max fps | `project.godot` |
| Signals, formats, economy, input rules | `docs/REGISTRY.md` |

## Layout
`autoload/` services, `core/` game logic, `ui/`, `scenes/`, `data/` JSON (+`levels/`), `tools/`, `fonts/`, `audio/`, `translations/`, `docs/`.

## Rules
- Do only the requested stage. If too big, split into Na/Nb (about 8 new/changed files max).
- Static typing, snake_case, one job per file, about 8KB max. One `class_name` per non-autoload class file.
- Each script starts with `##`: what it does and must NOT do.
- No magic numbers: `core/constants.gd` or JSON. Data lives in JSON, not code.
- Every visible string is a key in `translations/strings.csv` (en, fa): use `Loc.t/fmt`, and `Loc.num/digits` for numbers shown to the player. No hard-coded UI text.
- Build nodes in code (`_ready()`, `_draw()`); if a `.tscn` is needed, keep it minimal.
- UI and logic talk only through `EventBus` signals.
- Pointer input: touch events only (mouse is emulated as touch), see `docs/REGISTRY.md`.
- No commented-out code, `_old`/`_v2` files or duplicate logic.
- Targeted edits for existing files; full rewrite only if <150 lines or >40% changes.
- Check any external API/version (ads, IAP, stores, engine) on the web before coding.
- Never commit keystores, passwords or API keys.
- Do not repeat code in chat.

## Git
Branch `stage-N`, one-line English commits (`stage 3: road building`), PR to `main`. In the same change update `docs/PROGRESS.md`, this file table, and `docs/REGISTRY.md` if contracts changed.

## Do not read
`.godot/`, `*.import`, `*.uid`, binaries in `fonts/`, `audio/`; large `.tscn` files.

## Test
`godot --headless --path . --import` (once), then `godot --headless --path . --quit`. Save and rewards: `godot --headless --path . res://tools/test_save.tscn`. Roads: `godot --headless --path . res://tools/test_roads.tscn`. Caravans: `godot --headless --path . res://tools/test_caravan.tscn`. Economy: `godot --headless --path . res://tools/test_economy.tscn`. Level: `godot --headless --path . res://tools/test_level.tscn`. Levels: `godot --headless --fixed-fps 30 --path . res://tools/test_levels.tscn`. Generator: `godot --headless --fixed-fps 30 --path . res://tools/test_generator.tscn`. Play level N: `godot --path . res://scenes/game.tscn -- --level=N`. Map: run `res://scenes/game.tscn` (F6 in the editor). Full flow: run the project (boot -> menu). Tests print one line: `TEST PASS: x` / `TEST FAIL: x - reason`.

## Final reply (short, max about 15 lines)
Files, manual test steps, then in Persian:
```
## گزارش مرحله N — عنوان
- وضعیت:
- شاخه / PR / کامیت‌ها:
- فایل‌های جدید:
- فایل‌های تغییرکرده:
- API/سیگنال/ساختار داده‌ی جدید:
- تغییر در Registry:
- مشکلات شناخته‌شده:
- مرحله‌ی بعدی پیشنهادی:
```
