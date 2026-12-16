extends Node
## Audio: plays synthesized sounds for game events, clicks buttons, and loops soft music.
## Respects the `sfx` and `music` settings. Sounds come from data/juice.json (SfxSynth).
## Must NOT draw UI or hold game rules. Loads before GameState, so it reads settings only
## after startup (never in _ready).

var _sfx: Dictionary = {}  # name -> AudioStreamWAV
var _voices: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _last_played: Dictionary = {}  # name -> msec
var _min_gap_msec: int = 0
var _music_player: AudioStreamPlayer = AudioStreamPlayer.new()
var _music_streams: Dictionary = {}  # track -> AudioStreamWAV
var _music_building: Dictionary = {}  # track -> true
var _music_track: String = ""
var _audio: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_audio = JuiceConfig.section("audio")
	_min_gap_msec = int(float(_audio.get("min_gap_sec", 0.0)) * 1000.0)
	_build_voices()
	_build_sfx()
	_music_player.volume_db = float(_audio.get("music_volume_db", 0.0))
	add_child(_music_player)
	_connect_events()
	_start.call_deferred()


func play_sfx(sfx_name: String) -> void:
	if not bool(GameState.get_setting("sfx")) or not _sfx.has(sfx_name):
		return
	var now: int = Time.get_ticks_msec()
	if now - int(_last_played.get(sfx_name, -_min_gap_msec)) < _min_gap_msec:
		return
	_last_played[sfx_name] = now
	var voice: AudioStreamPlayer = _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	voice.stream = _sfx[sfx_name]
	voice.play()


## Starts a looping track (built on a worker thread the first time). An empty name stops music.
func play_music(track_name: String) -> void:
	_music_track = track_name
	if track_name.is_empty() or _music_streams.has(track_name):
		_refresh_music()
		return
	var spec: Dictionary = (_audio.get("music", {}) as Dictionary).get(track_name, {}) as Dictionary
	if spec.is_empty() or _music_building.has(track_name):
		return
	_music_building[track_name] = true
	WorkerThreadPool.add_task(_build_music_task.bind(
		track_name, spec, int(_audio.get("music_rate", 0)), float(_audio.get("chord_fade_sec", 0.0))
	))


func _start() -> void:
	play_music(str(_audio.get("default_music", "")))


func _build_voices() -> void:
	for i in int(_audio.get("sfx_voices", 1)):
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.volume_db = float(_audio.get("sfx_volume_db", 0.0))
		add_child(voice)
		_voices.append(voice)


func _build_sfx() -> void:
	var specs: Dictionary = _audio.get("sfx", {})
	for sfx_name: String in specs:
		_sfx[sfx_name] = SfxSynth.build_sfx(
			specs[sfx_name], int(_audio.get("sfx_rate", 0)),
			float(_audio.get("attack_sec", 0.0)), float(_audio.get("release_sec", 0.0))
		)


func _build_music_task(track_name: String, spec: Dictionary, rate: int, fade_sec: float) -> void:
	var stream: AudioStreamWAV = SfxSynth.build_music(spec, rate, fade_sec)
	_on_music_built.call_deferred(track_name, stream)


func _on_music_built(track_name: String, stream: AudioStreamWAV) -> void:
	_music_building.erase(track_name)
	_music_streams[track_name] = stream
	_refresh_music()


func _refresh_music() -> void:
	var stream: AudioStreamWAV = _music_streams.get(_music_track) as AudioStreamWAV
	if stream == null or not bool(GameState.get_setting("music")):
		_music_player.stop()
		return
	if _music_player.stream != stream:
		_music_player.stream = stream
	if not _music_player.playing:
		_music_player.play()


func _connect_events() -> void:
	EventBus.road_built.connect(func(_id: int, _a: String, _b: String, _cost: int) -> void: play_sfx("road_build"))
	EventBus.road_removed.connect(func(_id: int) -> void: play_sfx("road_remove"))
	EventBus.goods_delivered.connect(func(_node: String, _good: String, _amount: int) -> void: play_sfx("deliver"))
	EventBus.level_completed.connect(func(_id: int, _stars: int, _stats: Dictionary) -> void: play_sfx("win"))
	EventBus.level_failed.connect(func(_id: int, _reason: String) -> void: play_sfx("fail"))
	EventBus.post_purchased.connect(func(_id: String) -> void: play_sfx("purchase"))
	EventBus.upgrade_purchased.connect(func(_key: String, _level: int) -> void: play_sfx("purchase"))
	EventBus.ad_reward_granted.connect(func(_placement: String) -> void: play_sfx("purchase"))
	EventBus.setting_changed.connect(_on_setting_changed)
	get_tree().node_added.connect(_on_node_added)


func _on_setting_changed(key: String, _value: Variant) -> void:
	if key == "music":
		_refresh_music()


# Every button in the game clicks, no matter which screen builds it.
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).pressed.connect(play_sfx.bind("click"))
