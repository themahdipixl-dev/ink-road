class_name SfxSynth
extends RefCounted
## Builds AudioStreamWAV streams in code: short sound effects and a looping music pad.
## Must NOT play sounds, read settings or touch the scene tree (it runs on a worker thread).

const PCM_MAX: float = 32767.0
const BYTES_PER_SAMPLE: int = 2


## `spec`: {wave, segments: [[freq_start, freq_end, seconds, volume], ...]}.
static func build_sfx(spec: Dictionary, rate: int, attack_sec: float, release_sec: float) -> AudioStreamWAV:
	var samples: PackedFloat32Array = PackedFloat32Array()
	var wave: String = str(spec.get("wave", "sine"))
	var attack: float = maxf(attack_sec * rate, 1.0)
	var release: float = maxf(release_sec * rate, 1.0)
	var phase: float = 0.0
	for segment: Array in spec.get("segments", []):
		var count: int = int(float(segment[2]) * rate)
		for i in count:
			var t: float = float(i) / float(maxi(count - 1, 1))
			var freq: float = lerpf(float(segment[0]), float(segment[1]), t)
			phase = fmod(phase + freq / float(rate), 1.0)
			var env: float = minf(minf(float(i) / attack, float(count - i) / release), 1.0)
			samples.append(_wave(wave, phase) * float(segment[3]) * env)
	return _to_stream(samples, rate, false)


## `spec`: {bpm, volume, chords: [{notes: [Hz...], beats}]}. Every chord fades in and out,
## so the loop has no click.
static func build_music(spec: Dictionary, rate: int, fade_sec: float) -> AudioStreamWAV:
	var samples: PackedFloat32Array = PackedFloat32Array()
	var beat_sec: float = 60.0 / maxf(float(spec.get("bpm", 60.0)), 1.0)
	var volume: float = float(spec.get("volume", 0.5))
	var fade: float = maxf(fade_sec * rate, 1.0)
	for chord: Dictionary in spec.get("chords", []):
		var notes: Array = chord.get("notes", [])
		var count: int = int(float(chord.get("beats", 4.0)) * beat_sec * rate)
		var gain: float = volume / float(maxi(notes.size(), 1))
		for i in count:
			var env: float = minf(minf(float(i) / fade, float(count - i) / fade), 1.0)
			var sum: float = 0.0
			for freq: Variant in notes:
				sum += sin(TAU * float(freq) * float(i) / float(rate))
			samples.append(sum * gain * env)
	return _to_stream(samples, rate, true)


static func _wave(kind: String, phase: float) -> float:
	match kind:
		"triangle":
			return 4.0 * absf(phase - 0.5) - 1.0
		"square":
			return 1.0 if phase < 0.5 else -1.0
		_:
			return sin(phase * TAU)


static func _to_stream(samples: PackedFloat32Array, rate: int, looped: bool) -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * BYTES_PER_SAMPLE)
	for i in samples.size():
		bytes.encode_s16(i * BYTES_PER_SAMPLE, int(clampf(samples[i], -1.0, 1.0) * PCM_MAX))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream
