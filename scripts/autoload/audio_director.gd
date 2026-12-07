extends Node

## Direção de áudio: garante os buses, sintetiza os sons placeholder em memória
## (sem depender de assets externos) e toca os efeitos pedidos por `GameState.audio_cue`.
##
## Buses: Master (padrão do motor) -> SFX / Music.

signal cue_played(cue: String)

const MIX_RATE := 22050
const SFX_BUS := "SFX"
const MUSIC_BUS := "Music"
const VOICE_COUNT := 12
const MUSIC_DIR := "res://assets/audio/music"
const MUSIC_VOLUME_DB := -10.0

## Arquivo real por cue, sem extensão: tenta `.ogg` e depois `.wav`.
## Sem arquivo, a síntese abaixo continua valendo como placeholder.
const CUE_PATHS := {
	"slash": "res://assets/audio/sfx/slash",
	"hit": "res://assets/audio/sfx/hit",
	"death": "res://assets/audio/sfx/death",
	"chest": "res://assets/audio/sfx/chest",
	"door": "res://assets/audio/sfx/door",
	"trap": "res://assets/audio/sfx/trap",
	"altar": "res://assets/audio/sfx/altar",
	"boss": "res://assets/audio/sfx/boss",
	"level": "res://assets/audio/sfx/level",
	"secret": "res://assets/audio/sfx/secret",
	"ui_click": "res://assets/audio/sfx/ui_click",
	"equip": "res://assets/audio/sfx/equip",
}

var streams: Dictionary = {}
## Cues que vieram de arquivo (não da síntese). Vazio até um pack ser importado.
var asset_streams: Dictionary = {}
var music_player: AudioStreamPlayer
var current_music_track := "ambient"
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _music_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	_build_streams()
	_build_voices()
	_build_ambient()
	apply_volumes(GameState.sfx_volume, GameState.music_volume)
	GameState.audio_cue.connect(play_cue)
	if music_player != null and not music_player.playing:
		music_player.play()

func has_stream(cue: String) -> bool:
	return streams.has(cue)

## Distingue áudio importado do placeholder sintetizado.
func has_asset_stream(cue: String) -> bool:
	return asset_streams.has(cue)

func bus_name_for(cue: String) -> String:
	return MUSIC_BUS if cue == "ambient" else SFX_BUS

## Aplica volume linear (0..1) nos buses SFX e Music.
func apply_volumes(sfx_volume: float, music_volume: float) -> void:
	_set_bus_volume(SFX_BUS, sfx_volume)
	_set_bus_volume(MUSIC_BUS, music_volume)

func _set_bus_volume(bus: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		return
	var linear := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_mute(index, linear <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(linear, 0.001)))

func play_cue(cue: String) -> void:
	if not streams.has(cue):
		return
	var voice := _free_voice()
	if voice == null:
		return
	voice.stream = streams[cue]
	voice.bus = bus_name_for(cue)
	voice.play()
	cue_played.emit(cue)

## Para tudo e solta os streams das vozes (usado ao encerrar o processo).
func stop_all() -> void:
	for voice in _voices:
		voice.stop()
		voice.stream = null
	if music_player != null:
		music_player.stop()

func _free_voice() -> AudioStreamPlayer:
	if _voices.is_empty():
		return null
	for i in range(_voices.size()):
		var index := (_next_voice + i) % _voices.size()
		if not _voices[index].playing:
			_next_voice = (index + 1) % _voices.size()
			return _voices[index]
	_next_voice = (_next_voice + 1) % _voices.size()
	return _voices[_next_voice]

func _ensure_buses() -> void:
	for bus in [SFX_BUS, MUSIC_BUS]:
		if AudioServer.get_bus_index(bus) == -1:
			var index := AudioServer.bus_count
			AudioServer.add_bus(index)
			AudioServer.set_bus_name(index, bus)
			AudioServer.set_bus_send(index, "Master")

func _build_voices() -> void:
	for i in range(VOICE_COUNT):
		var voice := AudioStreamPlayer.new()
		voice.name = "Voice_%d" % i
		voice.bus = SFX_BUS
		add_child(voice)
		_voices.append(voice)

func _build_ambient() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "Ambient"
	music_player.bus = MUSIC_BUS
	music_player.volume_db = MUSIC_VOLUME_DB
	add_child(music_player)
	var file_stream := _load_audio_file(MUSIC_DIR.path_join("ambient"), true)
	if file_stream != null:
		asset_streams["ambient"] = file_stream
		streams["ambient"] = file_stream
		music_player.stream = file_stream
		return
	var drone := _synth_drone(4.0)
	streams["ambient"] = drone
	music_player.stream = drone

## Troca a faixa (arquivo em `assets/audio/music/<track>` ou drone sintetizado),
## com fade curto para não cortar o som no meio.
func play_music(track: String, fade: float = 0.8) -> void:
	if music_player == null:
		return
	current_music_track = track
	var stream := _load_audio_file(MUSIC_DIR.path_join(track), true)
	if stream == null:
		stream = streams.get("ambient") as AudioStream
	if stream == null:
		return
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	music_player.stream = stream
	if not music_player.playing:
		music_player.play()
	if fade <= 0.0:
		music_player.volume_db = MUSIC_VOLUME_DB
		return
	music_player.volume_db = -40.0
	_music_tween = create_tween()
	_music_tween.tween_property(music_player, "volume_db", MUSIC_VOLUME_DB, fade)

func _build_streams() -> void:
	_build_synth_streams()
	_load_asset_streams()

## Preenche os cues que já têm arquivo importado; o resto continua sintetizado.
func _load_asset_streams() -> void:
	asset_streams.clear()
	for cue in CUE_PATHS.keys():
		var stream := _load_audio_file(str(CUE_PATHS[cue]))
		if stream != null:
			streams[str(cue)] = stream
			asset_streams[str(cue)] = stream

func _load_audio_file(base_path: String, loop_music: bool = false) -> AudioStream:
	for extension in [".ogg", ".wav"]:
		var path: String = base_path + str(extension)
		if not ResourceLoader.exists(path):
			continue
		var resource: Resource = load(path)
		if resource is AudioStream:
			var stream := resource as AudioStream
			if loop_music:
				if stream is AudioStreamOggVorbis:
					(stream as AudioStreamOggVorbis).loop = true
				elif stream is AudioStreamWAV:
					(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			return stream
	return null

func _build_synth_streams() -> void:
	streams["slash"] = _synth_sweep(0.12, 1100.0, 260.0, 0.45, true)
	streams["hit"] = _synth_noise(0.09, 0.55, 0.15)
	streams["death"] = _synth_sweep(0.34, 340.0, 60.0, 0.5, false)
	streams["chest"] = _synth_arpeggio([523.0, 659.0, 880.0], 0.07, 0.35)
	streams["door"] = _synth_thud(0.22, 120.0, 0.5)
	streams["trap"] = _synth_sweep(0.16, 240.0, 90.0, 0.45, true)
	streams["altar"] = _synth_sweep(0.4, 300.0, 920.0, 0.3, false)
	streams["boss"] = _synth_boss_roar(0.6)
	streams["level"] = _synth_arpeggio([440.0, 554.0, 740.0, 988.0], 0.09, 0.4)
	streams["secret"] = _synth_thud(0.3, 90.0, 0.55)
	streams["ui_click"] = _synth_noise(0.045, 0.22, 0.55)
	streams["equip"] = _synth_thud(0.1, 320.0, 0.28)

## ---------- síntese ----------

static func _to_stream(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		var value := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, value)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream

func _synth_sweep(duration: float, from_hz: float, to_hz: float, volume: float, noisy: bool) -> AudioStreamWAV:
	var count := int(duration * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	var noise := 0.0
	for i in range(count):
		var t := float(i) / float(maxi(count - 1, 1))
		var freq := lerpf(from_hz, to_hz, t)
		phase += TAU * freq / float(MIX_RATE)
		var envelope := pow(1.0 - t, 1.6)
		var wave := sin(phase)
		if noisy:
			noise = lerpf(noise, randf_range(-1.0, 1.0), 0.35)
			wave = lerpf(wave, noise, 0.35)
		samples[i] = wave * envelope * volume
	return _to_stream(samples)

func _synth_noise(duration: float, volume: float, smooth: float) -> AudioStreamWAV:
	var count := int(duration * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var filtered := 0.0
	for i in range(count):
		var t := float(i) / float(maxi(count - 1, 1))
		filtered = lerpf(filtered, randf_range(-1.0, 1.0), smooth)
		samples[i] = filtered * pow(1.0 - t, 2.0) * volume
	return _to_stream(samples)

func _synth_thud(duration: float, freq: float, volume: float) -> AudioStreamWAV:
	var count := int(duration * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(maxi(count - 1, 1))
		phase += TAU * lerpf(freq, freq * 0.55, t) / float(MIX_RATE)
		var body := sin(phase) * pow(1.0 - t, 2.5)
		var grit := randf_range(-1.0, 1.0) * pow(1.0 - t, 6.0) * 0.25
		samples[i] = (body + grit) * volume
	return _to_stream(samples)

func _synth_arpeggio(notes: Array, step: float, volume: float) -> AudioStreamWAV:
	var per_note := int(step * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(per_note * notes.size())
	for n in range(notes.size()):
		var freq: float = float(notes[n])
		var phase := 0.0
		for i in range(per_note):
			var t := float(i) / float(per_note)
			phase += TAU * freq / float(MIX_RATE)
			var envelope := sin(PI * t) * (1.0 - t * 0.3)
			samples[n * per_note + i] = sin(phase) * envelope * volume
	return _to_stream(samples)

func _synth_boss_roar(duration: float) -> AudioStreamWAV:
	var count := int(duration * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase_a := 0.0
	var phase_b := 0.0
	for i in range(count):
		var t := float(i) / float(maxi(count - 1, 1))
		phase_a += TAU * lerpf(78.0, 48.0, t) / float(MIX_RATE)
		phase_b += TAU * lerpf(117.0, 72.0, t) / float(MIX_RATE)
		var tremolo := 0.75 + 0.25 * sin(t * TAU * 7.0)
		var envelope := sin(PI * t)
		samples[i] = (sin(phase_a) * 0.6 + sin(phase_b) * 0.4) * tremolo * envelope * 0.55
	return _to_stream(samples)

func _synth_drone(duration: float) -> AudioStreamWAV:
	var count := int(duration * MIX_RATE)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase_a := 0.0
	var phase_b := 0.0
	var phase_c := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		phase_a += TAU * 55.0 / float(MIX_RATE)
		phase_b += TAU * 82.5 / float(MIX_RATE)
		phase_c += TAU * 110.0 / float(MIX_RATE)
		var swell := 0.55 + 0.45 * sin(t * TAU)
		samples[i] = (sin(phase_a) * 0.5 + sin(phase_b) * 0.3 + sin(phase_c) * 0.2) * swell * 0.18
	return _to_stream(samples, true)
