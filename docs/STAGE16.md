# Stage 16 notes (supplements PROGRESS.md and REGISTRY.md)

## Progress
- Stage 16: done, committed to `main` (user request), nothing was executed. Date 2026-12-16.
- Stage 15 (ads, IAP): skipped for now by user request.

## Contracts (changes REGISTRY)
- `data/economy.json` replaces `posts.json` and `upgrades.json`: `rewards`, `offline_cap_sec`, `posts` (`income_per_hour` instead of `income_per_sec`), `price_growth`, `upgrades`, `sim`.
- `Economy` (static): `data()`, `reward(key)`. Reward numbers in `Constants` are now `static var`s read from it. Level budgets stay in the level files.
- `MetaCatalog`: `income_per_hour(owned) -> int`, `income_per_sec(owned) -> float`. `IdleIncome.earned(..., per_sec: float, ...)`.
- New signal `ad_shown(placement)`. Stage 15 `AdService` must emit it, and `ad_reward_granted`, and `purchase_completed`.
- `Analytics`: local only, `user://analytics.jsonl` and `user://analytics_state.json` (D1/D7). Setting `analytics` (absent = on).
- `PrivacyPanel`, `Constants.CONTACT_EMAIL`.
- `project.godot` `run/max_fps=60`; low processor mode outside the game scene.

## Known limits
- No analytics backend: events never leave the device.
- `CONTACT_EMAIL` is empty; set it before release. The privacy text must be revisited with stage 15.
- Caravans are already created once per level and reused, so no pool was added.
- Offline time shorter than one coin's worth is dropped.
- Post income is much lower than before: tune after device play.
- Simulator: `godot --headless --path . res://tools/sim_economy.tscn`.
- Acceptance (3 test sessions without crashes) is not checked.
