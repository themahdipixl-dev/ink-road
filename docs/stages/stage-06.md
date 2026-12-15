# Stage 6: goals, win/lose, stars, HUD
- `core/level_runner.gd`: timer, budget, goal check, stars.
- `ui/hud.gd`: budget, time, goal progress, pause, restart.
- `ui/result_popup.gd`: stars, coins earned, next/retry/menu.
- Lose: time out, or no budget with the goal unreachable (simple check).
- Signals `level_started/completed/failed`.

Accept: test level can be won and lost with the correct popup.
