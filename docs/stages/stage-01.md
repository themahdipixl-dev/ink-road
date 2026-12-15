# Stage 1: base autoloads
- `autoload/event_bus.gd`: all Registry signals.
- `autoload/game_state.gd` (coins, stars, level progress).
- `autoload/save_service.gd`: versioned JSON save/load.
- `autoload/audio_service.gd`: silent `play_sfx(name)`, `play_music(name)`.
- `autoload/analytics.gd`: `log_event(name, params)` prints.
- Register autoloads in `project.godot` and explain.

Accept: change coins, close and reopen the game, value persists.
