# Registry: contracts between stages
Any change must be noted in the stage report.

## Game
Route puzzle + tycoon with an idle meta layer. Cities are nodes; the player drags roads between them (roads cost money, length sets travel time); caravans move goods automatically. Goal: deliver amounts within budget and time (2-4 min per level). Markets: Cafe Bazaar, Myket, Google Play. Android first.

## Tech
- No image files: `_draw()`, Line2D, Polygon. Only fonts and audio are external.
- Black on plain white; gold `#C9A227` money/goals, red `#C0392B` errors.
- Languages fa (RTL) and en; font Vazirmatn (OFL).
- Ads and payment behind `AdService` / `IAPService`.

## Goods (distinct shapes)
`silk` circle, `spice` triangle, `carpet` square, `saffron` diamond, `tea` star.

## Node types
`producer` (rate/s), `consumer` (demand), `junction` (branching; storage later).

## Input
Project setting `emulate_touch_from_mouse=true`: game code handles only `InputEventScreenTouch` / `InputEventScreenDrag` (mouse works on desktop through emulation). Mouse wheel (`InputEventMouseButton`) is used only for desktop zoom. Map input goes through `_unhandled_input`.

## Map classes (stage 2)
- `City` (Node2D): `setup(node_dict)`, `city_id`, `type` (`City.Type`), `good`, `demand`, `contains_point(world_pos)`, `get_touch_radius()` (>= 48px).
- `Goods`: `draw_icon(canvas, good, center, radius, color)`. `ShapeDraw`: `regular_polygon`, `star`.
- `MapCamera` (Camera2D): one-finger pan, pinch/wheel zoom 0.5-2.5, `is_pan_blocked: Callable(world_pos) -> bool`, `screen_to_world(pos)`.
- Test map: `data/levels/test_map.json` (same node format as level JSON).

## Road classes (stage 3)
- `RoadBuilder` (Node2D): `setup(camera, budget, cost_per_unit)`, `register_city(city)`, `budget`, `graph`, `get_cost(a, b)`, `can_build(a, b)`, `try_build(a, b) -> bool`, `remove_road(id)`.
- `MapGraph`: `add_node`, `get_node_position`, `get_length`, `has_edge`, `add_edge`, `get_edge(id) -> {a, b, cost}`, `remove_edge`, `find_edge_near(point, max_distance) -> int`.
- Road ids start at 1. Cost = `ceil(length x road_cost_per_unit)`, refund = `floor(cost x 0.5)`.

## Caravan classes (stage 4)
- `PathFinder.find_path(graph, from_id, to_id) -> Array[String]` (empty if unreachable).
- `Caravan` (Node2D): `setup(id, graph, start_node, capacity, speed)`, `go_to(node_id) -> bool`, `is_moving()`, `on_roads_changed()`, `at_node`, `load_amount`, `capacity`. Emits `caravan_spawned`, `caravan_arrived` (also when a cut-off trip stops early: check `at_node`).
- `MapGraph.get_neighbors(node_id) -> Array[String]`.
- Caravan speed is design px per second.

## Economy classes (stage 5)
- `OutputQueue` (RefCounted): `setup(good, rate, capacity)`, `tick(delta)`, `stock`, `available()`, `reserve(n)`, `release(n)`, `take_reserved(n) -> int`. Capacity is `Constants.PRODUCER_QUEUE_CAPACITY`; a full queue stops producing.
- `OrderBook` (RefCounted): `add_consumer(id, demand)`, `get_consumer_ids()`, `get_target/get_delivered(id, good)`, `open_amount(id, good)` (target - delivered - reserved), `reserve/release/deliver(id, good, n)`, `total_target/total_delivered(good)`.
- `Dispatcher` (Node): `setup(graph, cities, capacity, speed, count)`, `orders`, `caravans`, `get_stock(producer_id)`. Caravans start at the first producer. Free caravan: nearest producer (by road length) with a full load ready (`min(capacity, open need, queue cap)`) -> nearest consumer that needs that good; both legs need a path. One good per trip. Roads cut before pickup cancel the job; a loaded caravan keeps retrying its consumer.
- `City`: `rate` (producer), `delivered` (consumer, updated from `goods_delivered`, drawn as `delivered/needed` under the city).
- `goods_delivered` is emitted per delivery; `order_progress(good, current, target)` holds totals over all consumers for that good.

## Level classes (stage 6)
- `LevelRunner` (Node): `setup(level, reach)`, `time_left`, `is_over`, `count_stars(...)` (static). Goals come from `goals.deliver`, counted over all consumers. On a win it reads the old stars, grants `RewardCalc.level_reward(old_stars, stars)` with `GameState.add_coins`, puts `{budget_left, time_left, coins}` in `stats`, then pauses the tree.
- `Hud`, `ResultPopup` (CanvasLayer, process always). `game.gd` handles `pause_requested` and `restart_requested`.
- `ReachCheck.is_goal_unreachable(goals, delivered, budget)`: true only if budget plus refunds cannot connect an unmet goal (lower bound) and all caravans are idle and empty.

## Level loading (stage 7)
- `LevelLoader` (static): `load_level(path) -> Dictionary` ({} + `push_error` per problem), `validate(level) -> Array[String]`, `level_path(id)`, `start_path()`, `requested_path` (set it to choose the level).
- `data/goods.json`: `goods: [{key, name_key, shape}]`; `Goods.exists(key)` replaces `Goods.SHAPES`; `Goods.keys()` lists the keys in file order (stage 11).
- `RoadBuilder.add_preset(a, b)`: free, permanent road (edge cost 0).
- A consumer demands at most 2 goods.

## Scene flow and menus (stage 8)
- Flow: `boot` (0.8 s) -> `main_menu` -> `level_select` -> `game`; `settings` from the main menu. Scene paths are `Constants.SCENE_*`.
- Change scene only with `EventBus.scene_change_requested(path)`. `SceneManager` (autoload, after GameState) fades out (`FADE_SEC`), unpauses the tree, calls `change_scene_to_file`, fades in. Requests during a change are ignored.
- Start a level: set `LevelLoader.requested_path = LevelLoader.level_path(id)`, then request `Constants.SCENE_GAME`. Result popup Next does this for `level_id + 1` while `<= Constants.LEVEL_COUNT`; Menu goes to level select.
- Back: Android back (`NOTIFICATION_WM_GO_BACK_REQUEST`, project `quit_on_go_back=false`) and `ui_cancel` use `Constants.BACK_TARGETS` (game -> level select, level select/settings -> main menu); the main menu quits; boot ignores it.
- `SceneManager` sets `root.theme = ThemeBuilder.build()` (Button and Label styles, default font) after `Loc.apply_language` (stage 14).
- `GameState`: `is_level_unlocked(id)` (level `START_LEVEL` always, else the previous level completed), `get_setting(key) -> Variant`, `set_setting(key, value)` (keys `sfx`, `music`, `haptics`, `language`, `tutorial`, `digits`; saved at once).
- `UiFactory.menu_button(text, on_pressed)`, `UiFactory.scene_button(text, scene_path)`. `LevelButton.setup(level_id, stars, unlocked, on_press)`.

## Coins and robust save (stage 9)
- `RewardCalc.level_reward(old_stars, new_stars) -> int` (static, pure): first win = `new_stars x COINS_PER_STAR + COINS_LEVEL_BONUS`; more stars than before = `(new - old) x COINS_PER_STAR`; no improvement = `COINS_REPLAY` (5); no stars = 0. `LevelRunner` reads the old stars before `level_completed` makes `GameState` store the new ones.
- `SaveService.load_data(path)` never fails: valid main file, else the `.bak` copy (the corrupt main is kept as `.corrupt`), else defaults. Then `SaveMigration.migrate` and `SaveMigration.sanitize`.
- `SaveService.save_data(data, path)`: writes `.tmp`, copies the previous valid save to `.bak`, renames `.tmp` over the main file. `delete_files(path)` removes main, `.bak`, `.tmp`, `.corrupt`.
- `SaveMigration.migrate(data)`: runs one `_upgrade_step` per version from the stored version (missing = 0) to `SAVE_VERSION`; a newer version loads as is. `sanitize(data)`: coins clamped to `0..SAVE_MAX_COINS`, `level_stars` keeps only integer keys with 1-3 stars, `total_stars` recomputed. To change the save format: bump `Constants.SAVE_VERSION`, add a `match` case in `_upgrade_step`, add a test in `tools/test_save.gd`.
- `GameState.reset_progress()` (debug only, called from Settings when `OS.is_debug_build()`): erases coins, stars and all save files, keeps settings, emits `coins_changed` and `stars_changed`.

## Meta layer (stage 10)
- `data/posts.json`: `offline_cap_sec`, `posts: [{id, name, price, income_per_sec, pos}]` (bought in order). `data/upgrades.json`: `price_growth`, `upgrades: [{key, name, base_price, max_level, step, effect}]`.
- `MetaCatalog` (static): `posts()`, `upgrades()`, `income_per_sec(owned)`, `upgrade_price(key, level)`, `upgrade_effect(key, level)`, `offline_cap_sec()`.
- `IdleIncome` (static): `earned(last_seen, now, per_sec, cap)`, `next_last_seen(last_seen, now)` (never goes back unless more than `CLOCK_RESYNC_SEC` ahead).
- `GameState`: `buy_post(id)`, `buy_upgrade(key)`, `get_upgrade_level(key)`, `get_owned_posts()`, `get_pending_income()`, `claim_offline_income(multiplier)`. Income accrues into `pending_income` on start and resume; `last_seen_unix` is stored every `HEARTBEAT_SEC`, on every save, pause and exit.
- Upgrades are applied in `game.gd`: speed x(1+e), capacity +e, road cost x(1-e). `Dispatcher.setup(..., count, capacity_bonus)`: departure waits only for the base load.
- Save version 2: added `pending_income`.

## Generator, daily mission, weekly map (stage 11)
- `data/generator.json`: `road_cost_per_unit`, `rate_step`, `layout` (3x5 jittered grid in 1080x1920 space; `roles` = grid rows per node role), `timing` (`draw_base_sec`, `draw_per_road_sec`, `time_round_sec`, `budget_round`, `min_budget_gap`, `star_share`), `tiers` (5 entries, tier 1 easiest: node counts, `goods_per_consumer`, demand and rate ranges, `caravans`, `capacity`, `speed`, `budget_slack`, `time_slack`).
- `LevelGenerator` (static): `generate(seed, difficulty) -> Dictionary` (same seed + tier = same level; {} + `push_error` only if no valid level in `MAX_ATTEMPTS`), `check(level) -> String`, `tier_count()`, `config()`. One producer per good; every produced good is demanded; goal = total demand. Level id 0, no `special`.
- `LevelSolver` (static): `solve(level) -> Array` of `[id, id]` (minimum spanning tree over all nodes, dead-end junctions removed), `total_cost(level, roads)`, `draw_seconds(road_count, timing)`, `estimate_seconds(level, roads)` (pessimistic: slowest good's production + all trips as full-network round trips / caravans + one more round trip; INF if not connected), `verify(level, timing) -> String` ("" = solvable: JSON rules, road length, cost <= budget, connected, 2 and 3 stars reachable).
- Fitting: budget = cost x `budget_slack` (rounded up, at least cost + `min_budget_gap`); `time_limit` = estimate x `time_slack` + draw time (rounded up); `two_budget_left` and `three_time_left` = `star_share` of the spare budget / time.
- `DailyMission` (static): `today_index()` (days since 1970-01-01 of the local date), `weekday_of(day)` (0 = Monday), `week_start(day)`, `date_key(day)` / `index_of_key(key)` ("YYYY-MM-DD", INVALID_INDEX if bad), `current_streak(daily, today)`, `next_streak(daily, key)`, `is_done(daily, kind, key)`, `reward(kind, streak, stars)`, `sanitize(raw)`, `daily_level(day)`, `weekly_level(day)`. Seeds: `day x DAILY_SEED_MULT + DAILY_SEED_SALT`; weekly uses the week start with the `WEEKLY_` constants. Tier: `Constants.DAILY_DIFFICULTY[weekday]`; weekly `WEEKLY_DIFFICULTY`.
- Generated levels: id `-1` (daily) / `-2` (weekly) and `special: {kind: "daily"|"weekly", key: day index (daily) or week start index (weekly)}`. `GameState` ignores `level_completed` for negative ids (no stars).
- `LevelLoader.use_generated(level)` stores the level and sets `requested_path = GENERATED_PATH`; `load_level(GENERATED_PATH)` validates and returns a copy; `is_generated()`. Setting `requested_path` to a normal level leaves this mode. Back and the popup Menu from a generated level go to `SCENE_DAILY`; Next is disabled; Retry reloads the same level.
- Rewards (paid once per day / week, replays pay 0): daily = `DAILY_REWARD_BASE` + (min(streak, `DAILY_STREAK_CAP`) - 1) x `DAILY_STREAK_STEP` + stars x `COINS_PER_STAR`; weekly = `WEEKLY_REWARD_BASE` + stars x `WEEKLY_REWARD_PER_STAR`. Streak: yesterday done = +1, today again = unchanged, else 1. `LevelRunner` asks `GameState.claim_special(special, stars) -> {coins, streak}` (records, does not add coins) and puts `streak` in `stats` for daily missions; the popup shows it.
- `GameState`: `get_daily() -> Dictionary` (copy), `claim_special(special, stars)`.
- Scene `daily` (`SCENE_DAILY`, from the main menu button "Daily"; back -> main menu).
- Save version 3: `daily.weekly_week` (date key of the Monday of the last finished weekly map). `daily.last_date` is the date key of the last finished daily mission.

## Juice (stage 12)
- `data/juice.json`: `audio` (`sfx_rate`, `music_rate`, volumes in dB, `sfx_voices`, `min_gap_sec`, `attack_sec`, `release_sec`, `chord_fade_sec`, `default_music`, `sfx: {name: {wave: sine|triangle|square, segments: [[freq_start, freq_end, seconds, volume], ...]}}`, `music: {track: {bpm, volume, chords: [{notes: [Hz], beats}]}}`), `fx` (`max_nodes`, `road_draw_sec`, `road_draw_ease`, `pop_*`, `bursts: {road|delivery|win: {count, speed, speed_min, life, size, drag}}`, `shake: {event: [strength_px, seconds]}`), `haptics` (`event: milliseconds`).
- `JuiceConfig.section(key) -> Dictionary` (static, cached): `audio`, `fx`, `haptics`.
- `SfxSynth` (static, thread-safe): `build_sfx(spec, rate, attack, release)`, `build_music(spec, rate, fade)` -> `AudioStreamWAV` (16-bit mono; music loops).
- `AudioService.play_sfx(name)` (needs the `sfx` setting on; same sound is rate-limited by `min_gap_sec`), `play_music(track)` (needs the `music` setting on; empty name stops; builds the track on a worker thread the first time). It also plays sounds for `road_built` (`road_build`), `road_removed` (`road_remove`), `goods_delivered` (`deliver`), `level_completed` (`win`), `level_failed` (`fail`), `post_purchased` / `upgrade_purchased` / `ad_reward_granted` (`purchase`), and `click` for every `BaseButton` added to the tree. Starts the `default_music` track after startup. Process mode: always (sounds play while the tree is paused).
- `Haptics.pulse(event_name)` (static): vibrates for `haptics[event_name]` ms if the `haptics` setting is on.
- `Juice` (Node2D, in `game.gd`): `setup(camera, cities)`. Bursts at both cities on `road_built`, at the city plus a `FxCoinPop` ("+N") on `goods_delivered`, a gold burst at the camera center on `level_completed`; shake through `Camera2D.offset`; haptics on road built/removed, delivery, win, lose. Live effect nodes are capped by `fx.max_nodes`.
- `Road` grows out of its first node over `road_draw_sec` (presets too).
- New signal `setting_changed(key, value)`: emitted by the Settings screen after a toggle; `AudioService` reacts to `music`.
- Android export (stage 17) needs the VIBRATE permission for haptics.

## Tutorial (stage 13)
- `data/tutorial.json`: `tuning` (hand animation numbers and phase fractions, banner font size and layer, `step_default_sec`) and `levels: {"1": [step, ...], "2": [...], "3": [...]}`. A step: `text` (a translation key, stage 14), optional `hand` (`{kind: "tap", at: city_id}` or `{kind: "drag", from: city_id, to: city_id}`), `advance` (`road_built` | `goods_delivered` | `timer`), optional `seconds` for `timer`. A level with no entry has no tutorial; city ids that do not exist hide the hand.
- `TutorialConfig` (static, cached): `steps_for(level_id) -> Array`, `last_level() -> int`, `tuning(key) -> float`, and the static flag `replay` (show the tutorial even on completed levels).
- `Tutorial` (Node, created by `game.gd` after the level is built): `setup(level_id, cities)`. Active only when the level has steps, the `tutorial` setting is on, and the level is not completed (or `TutorialConfig.replay`). Shows one step at a time through `tutorial_text_changed` (payload: the step's text key; `TutorialBanner` translates it); advances on `road_built` / `goods_delivered` (any road or delivery) or a timer; stops on `level_completed`, `level_failed` and skip. Completing the last tutorial level (3) or skipping sets the setting `tutorial` to false and clears `replay`. Restart or retry restarts the steps of that level. Logs `tutorial_started`, `tutorial_skipped {level, step}`, `tutorial_completed`.
- `TutorialHand` (Node2D, world space, z-index from tuning): `show_tap(at)`, `show_drag(from, to)`, `hide_hand()`. `TutorialBanner` (CanvasLayer, layer from tuning): shows the text under the HUD (`HUD_HEIGHT` top margin) and a Skip button at the bottom; ignores mouse except the button; hides on level end.
- Settings screen: "Replay tutorial" sets the `tutorial` setting, `TutorialConfig.replay = true`, `requested_path` = level `START_LEVEL`, and opens the game scene.
- Setting `tutorial` (bool, default true) lives in `settings`; no save version bump (the defaults merge adds it).

## Localization (stage 14)
- `translations/strings.csv`: header `keys,en,fa`, one key per row (quote fields that contain commas). `strings.csv.import` uses the `keep` importer: Godot does not convert the file and exports it as is. Add a language = add a column and the code to `Constants.LOC_LANGUAGES` / `LOC_LANGUAGE_NAMES`.
- `Loc` (static, `core/loc.gd`): `load_translations()` (once, lazy; registers one `Translation` per column), `apply_language(code)` (sets the TranslationServer locale; unknown code = `LOC_DEFAULT_LANGUAGE` `fa`), `language()`, `is_rtl()`, `t(key)` (key itself when missing), `t_or(key, fallback)`, `fmt(key, args)` (`t(key) % args`, then digits), `num(int)`, `digits(text)`, `uses_persian_digits()`, `font()`.
- Text direction: the locale decides. For `fa` Godot mirrors containers (HBox order, grid columns) and shapes text right-to-left on its own; no per-screen code. Map screens with absolute positions (trading post map, game map) are not mirrored.
- Language switch (Settings): stores `language`, `Loc.apply_language`, emits `language_changed` and `setting_changed`, reloads the Settings scene. Every screen builds its text in `_ready()`, so a screen opened afterwards is already in the new language. `SceneManager._ready` applies the saved language before the first scene.
- Digits: setting `digits` (`"fa"` | `"en"`); absent = Persian digits when the language is `fa`. Every number shown to the player goes through `Loc.num/digits/fmt` (also in `draw_string` nodes: city counts, caravan load, road cost, coin pop). Dates stay Gregorian.
- Keys: UI strings are named by screen (`MENU_*`, `RESULT_*`, `DAILY_*`, `SETTING_*`, `POSTS_*`, `UPGRADES_*`, `OFFLINE_*`, `TUT_<level>_<step>`). Posts and upgrades look up `POST_<n>` (post id upper-cased), `UPGRADE_<KEY>` and `UPGRADE_<KEY>_EFFECT`, falling back to the `name` / `effect` in their JSON.
- Font: `Loc.font()` loads `res://fonts/Vazirmatn-Regular.ttf` if present, else a `SystemFont` (`Constants.LOC_FONT_FALLBACKS`). `ThemeBuilder.build` sets it as the theme default font and as `ThemeDB.fallback_font`. Get the file with `sh tools/fetch_font.sh` (SIL OFL; keep `fonts/OFL-Vazirmatn.txt`).
- Export (stage 17): `strings.csv` ships through the `keep` importer; JSON data files still need the non-resource export filter (`*.json`).

## EventBus signals
```gdscript
signal level_started(level_id: int)
signal level_completed(level_id: int, stars: int, stats: Dictionary)
signal level_failed(level_id: int, reason: String) # "budget" | "time"
signal road_built(road_id: int, a_id: String, b_id: String, cost: int)
signal road_removed(road_id: int)
signal caravan_spawned(caravan_id: int)
signal caravan_arrived(caravan_id: int)
signal goods_delivered(node_id: String, good: String, amount: int)
signal order_progress(good: String, current: int, target: int)
signal goal_progress(good: String, current: int, target: int)
signal level_time_changed(seconds_left: int)
signal pause_requested(paused: bool)
signal restart_requested
signal budget_changed(left: int)
signal coins_changed(total: int)
signal stars_changed(total: int)
signal ad_reward_granted(placement: String)
signal purchase_completed(product_id: String)
signal language_changed(code: String)
signal scene_change_requested(scene_path: String)
signal offline_income_ready(amount: int)
signal post_purchased(post_id: String)
signal upgrade_purchased(key: String, level: int)
signal setting_changed(key: String, value: Variant)
signal tutorial_text_changed(text: String) # translation key; empty hides the banner
signal tutorial_skipped
```

## Autoload API (load order as listed)
- `SaveService`: `load_data(path) -> Dictionary`, `save_data(data, path) -> bool`, `delete_files(path)`, `default_data()`.
- `Analytics`: `log_event(event_name, params)`.
- `AudioService`: `play_sfx(name)`, `play_music(track)` (see Juice, stage 12).
- `GameState`: `coins`, `total_stars`, `add_coins(n)`, `spend_coins(n) -> bool`, `get_level_stars(id)`, `is_level_completed(id)`, `is_level_unlocked(id)`, `set_level_stars(id, stars)`, `get_setting(key)`, `set_setting(key, value)`, `get_daily()`, `claim_special(special, stars)`, `reset_progress()`. Records stars on `level_completed` (not for negative ids).
- `SceneManager`: no public API; reacts to `scene_change_requested` and the back button; applies the saved language and the theme at startup.

## Level JSON (`data/levels/level_001.json`)
```json
{"id":1,"name_key":"LEVEL_1","budget":300,"time_limit":120,
 "road_cost_per_unit":0.2,"caravan_capacity":4,"caravan_speed":120,
 "nodes":[
  {"id":"a","type":"producer","pos":[200,500],"good":"silk","rate":0.5},
  {"id":"b","type":"consumer","pos":[800,1300],"demand":{"silk":10}},
  {"id":"j1","type":"junction","pos":[500,900]}],
 "preset_roads":[["a","j1"]],
 "caravan_count":1,
 "goals":{"deliver":{"silk":10}},
 "stars":{"two_budget_left":50,"three_time_left":40}}
```
`caravan_count` is optional (default 1). Positions are in 1080x1920 space. 1 star: goal done. 2: also budget left >= `two_budget_left`. 3: 2 stars and time left >= `three_time_left`. Generated levels (stage 11) have the same format plus the optional `special` key.

## Save (`user://save.json`, plus `.bak`, `.tmp`, `.corrupt`)
```json
{"version":3,"coins":0,"total_stars":0,"level_stars":{"1":3},
 "owned_posts":["post_1"],"upgrades":{"speed":0,"capacity":0,"road_discount":0},
 "last_seen_unix":0,"pending_income":0,
 "settings":{"language":"fa","sfx":true,"music":true,"haptics":true,"tutorial":true},
 "ads_removed":false,"daily":{"last_date":"","streak":0,"weekly_week":""},"analytics_id":""}
```
Optional `settings.digits` (`"fa"` | `"en"`, stage 14) is added when the player picks a digit style; no version bump.

## Economy (initial)
- 1 star = 10 coins; completion bonus 20 coins (first win only; replay rules: see stage 9 above).
- First trading post: 200 coins, 1 coin/s, offline cap 8h.
- Upgrades: 5 levels, each price x1.8 the previous.
- Meta: permanent coins, trading posts, upgrades (speed, capacity, road discount), daily mission, weekly map, simple season pass.

## Rewarded ad placements
`level_double_reward`, `level_extra_budget`, `idle_collect_x2`, `daily_gift`, `hint`
