class_name GameAudio
extends Node

const RATE := 22050

var engine: AudioStreamPlayer
var wind: AudioStreamPlayer
var music: AudioStreamPlayer
var sounds := {}
var music_task := -1
var engine_fade: Tween

func _ready() -> void:
	_add_bus("Music")
	_add_bus("SFX")
	var muffle := AudioEffectLowPassFilter.new()
	muffle.cutoff_hz = 600.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), muffle)
	muffled(false)

	engine = _player(_engine_loop(), -60.0)
	wind = _player(_tone(1, 1, 2.0, 1.0, false), -60.0)
	sounds["coin"] = _player(_chime([392.0], 0.0, 0.13), -17.0)
	sounds["boost"] = _player(_tone(140, 420, 0.5, 0.35, true), -12.0)
	sounds["pickup"] = _player(_chime([523.0, 659.0, 784.0], 0.07, 0.5), -10.0)
	sounds["beep"] = _player(_chime([523.0], 0.0, 0.3), -10.0)
	sounds["go"] = _player(_chime([784.0, 1047.0], 0.05, 0.6), -9.0)
	sounds["click"] = _player(_chime([660.0], 0.0, 0.09), -16.0)
	sounds["shield"] = _player(_chime([784.0, 523.0, 392.0], 0.07, 0.5), -8.0)
	sounds["crash"] = _player(_tone(120, 32, 1.1, 0.6, true), -4.0)
	sounds["close"] = _player(_swoosh(), -11.0)
	music = _player(null, -13.0, "Music")
	# the soundtrack is rendered in the background so the game opens at once
	music_task = WorkerThreadPool.add_task(_render_music)

func _exit_tree() -> void:
	if music_task != -1:
		WorkerThreadPool.wait_for_task_completion(music_task)

func _add_bus(title: String) -> void:
	if AudioServer.get_bus_index(title) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, title)
	AudioServer.set_bus_send(index, "Master")

func _player(stream: AudioStream, volume: float, bus := "SFX") -> AudioStreamPlayer:
	var node := AudioStreamPlayer.new()
	node.stream = stream
	node.volume_db = volume
	node.bus = bus
	node.max_polyphony = 3
	add_child(node)
	return node

func play(sound: String, pitch := 1.0) -> void:
	var node: AudioStreamPlayer = sounds[sound]
	node.pitch_scale = pitch
	node.play()

func set_levels(music_on: bool, sfx_on: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not music_on)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not sfx_on)

func muffled(value: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Music"), 0, value)

func start_engine() -> void:
	engine.stream_paused = false
	wind.stream_paused = false
	engine.pitch_scale = 0.7
	engine.volume_db = -60.0
	wind.volume_db = -60.0
	engine.play()
	wind.play()
	# silent under the countdown, then rises gently as you pull away
	if engine_fade:
		engine_fade.kill()
	engine_fade = create_tween()
	engine_fade.tween_property(engine, "volume_db", -23.0, 1.5).set_delay(2.6)

func stop_engine() -> void:
	if engine_fade:
		engine_fade.kill()
	engine.stop()
	wind.stop()

func hold_engine(value: bool) -> void:
	engine.stream_paused = value
	wind.stream_paused = value

func drive(speed: float, boosting: float) -> void:
	engine.pitch_scale = clampf(0.6 + speed / 75.0 + boosting * 0.2, 0.5, 2.4)
	wind.volume_db = linear_to_db(clampf((speed - 30.0) / 260.0, 0.001, 0.28))

func _stream(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = samples.size()
	return stream

# soft notes, one after another, with a gentle start and no buzz
func _chime(notes: Array, spacing: float, seconds: float) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(RATE * (seconds + spacing * notes.size())))
	for n in notes.size():
		var pitch: float = notes[n]
		var first := int(RATE * spacing * n)
		for i in range(first, samples.size()):
			var t := float(i - first) / RATE
			var level := minf(1.0, t / 0.008) * exp(-t * 5.0 / seconds)
			samples[i] += (sin(TAU * pitch * t) + 0.15 * sin(TAU * pitch * 2.0 * t)) * level * 0.3
	for i in mini(400, samples.size()):
		samples[samples.size() - 1 - i] *= i / 400.0
	return _stream(samples, false)

func _tone(from: float, to: float, seconds: float, noise: float, fade: bool) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(RATE * seconds))
	var phase := 0.0
	var soft := 0.0
	for i in samples.size():
		var t := float(i) / samples.size()
		phase += lerpf(from, to, t) / RATE
		soft = lerpf(soft, randf_range(-1.0, 1.0), 0.25)
		var wave := (sin(TAU * phase) + 0.4 * sin(TAU * phase * 2.0) + 0.2 * sin(TAU * phase * 3.0)) / 1.6
		samples[i] = lerpf(wave, soft * 2.0, noise) * 0.45 * (pow(1.0 - t, 2.0) if fade else 1.0)
	return _stream(samples, not fade)

func _engine_loop() -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(RATE)
	for i in samples.size():
		var t := float(i) / RATE
		var value := sin(TAU * 56.0 * t) + 0.5 * sin(TAU * 112.0 * t) + 0.2 * sin(TAU * 168.0 * t) + 0.3 * sin(TAU * 28.0 * t)
		samples[i] = value * 0.3
	return _stream(samples, true)

# a light puff of air
func _swoosh() -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(RATE * 0.35))
	var low := 0.0
	var softer := 0.0
	for i in samples.size():
		var t := float(i) / samples.size()
		low = lerpf(low, randf_range(-1.0, 1.0), 0.12)
		softer = lerpf(softer, low, 0.2)
		samples[i] = softer * pow(sin(PI * t), 2.0) * 2.2
	return _stream(samples, false)

# four bars of synthwave: kick, gated snare, hats, saw bass, arpeggio and pad
func _render_music() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var step := int(RATE * 60.0 / 104.0 / 4.0)
	var roots: Array[float] = [55.0, 43.65, 65.41, 49.0]
	var thirds: Array[float] = [1.1892, 1.2599, 1.2599, 1.2599]
	var samples := PackedFloat32Array()
	samples.resize(step * 64)
	var bass_low := 0.0
	for n in 64:
		var bar := int(n / 16.0)
		var root := roots[bar]
		var third := thirds[bar]
		var pattern: Array[float] = [4.0, 6.0, 8.0, 4.0 * third, 6.0, 8.0, 8.0 * third, 6.0]
		var note := root * pattern[n % 8]
		for i in step:
			var t := float(i) / RATE
			var place := (n % 16) * step + i
			var bar_time := float(place) / RATE
			var beat := float((n % 4) * step + i) / (step * 4)
			var duck := 0.35 + 0.65 * minf(1.0, beat * 1.6)
			var value := 0.0
			if n % 4 == 0:
				value += sin(TAU * (48.0 * t + 4.5 * (1.0 - exp(-28.0 * t)))) * exp(-14.0 * t) * 0.55
			if n % 8 == 4:
				value += rng.randf_range(-1.0, 1.0) * exp(-13.0 * t) * 0.22
			if n % 2 == 1:
				value += rng.randf_range(-1.0, 1.0) * exp(-80.0 * t) * 0.09
			var saw := 2.0 * fposmod(root * t, 1.0) - 1.0
			bass_low = lerpf(bass_low, saw, 0.10)
			value += bass_low * exp(-5.0 * t) * 0.42 * duck
			value += (sin(TAU * note * t) + 0.35 * sin(TAU * note * 2.0 * t)) * exp(-12.0 * t) * 0.13
			var swell := minf(1.0, minf(place / 1500.0, (step * 16 - place) / 1500.0))
			var pad := sin(TAU * root * 4.0 * bar_time) + sin(TAU * root * 4.0 * third * bar_time) + sin(TAU * root * 6.0 * bar_time)
			value += pad * 0.045 * swell * duck
			samples[n * step + i] = value * minf(1.0, (step - i) / 60.0)
	_start_music.call_deferred(_stream(samples, true))

func _start_music(stream: AudioStreamWAV) -> void:
	music.stream = stream
	music.volume_db = -40.0
	music.play()
	create_tween().tween_property(music, "volume_db", -13.0, 1.5)
