extends Node

@export_group("Perso")
@export var jump: AudioStream
@export var land: AudioStream
@export var eat: AudioStream
@export var freeze: AudioStream
@export var unfreeze: AudioStream
@export var refused: AudioStream
@export var grow: AudioStream
@export var shrink: AudioStream
@export var bounce: AudioStream

@export_group("Objets")
@export var plate_press: AudioStream
@export var plate_release: AudioStream
@export var wall_open: AudioStream
@export var wall_close: AudioStream
@export var fruit_unlock: AudioStream
@export var letter: AudioStream

@export_group("Jeu")
@export var select: AudioStream
@export var restart: AudioStream
@export var victory: AudioStream
@export var music: AudioStream

@export_group("Volume")
@export var sfx_volume_db := 0.0
@export var music_volume_db := -8.0

const VOICES := 8
const SETTINGS_PATH := "user://settings.cfg"

var master_level := 1.0
var music_level := 1.0
var sfx_level := 1.0

var voices: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	load_settings()
	if music:
		music_player.stream = music
		music_player.play()

func play(sound: StringName, pitch_variation := 0.05) -> void:
	var stream = get(sound)
	if not stream is AudioStream:
		return
	for voice in voices:
		if not voice.playing:
			voice.stream = stream
			voice.volume_db = sfx_volume_db + linear_to_db(sfx_level)
			voice.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
			voice.play()
			return

func set_levels(master: float, music_value: float, sfx: float) -> void:
	master_level = master
	music_level = music_value
	sfx_level = sfx
	_apply()

func _apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(master_level))
	AudioServer.set_bus_mute(0, master_level <= 0.0)
	music_player.volume_db = music_volume_db + linear_to_db(music_level)
	for voice in voices:
		if voice.playing:
			voice.volume_db = sfx_volume_db + linear_to_db(sfx_level)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_level)
	config.set_value("audio", "music", music_level)
	config.set_value("audio", "sfx", sfx_level)
	config.save(SETTINGS_PATH)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		master_level = config.get_value("audio", "master", 1.0)
		music_level = config.get_value("audio", "music", 1.0)
		sfx_level = config.get_value("audio", "sfx", 1.0)
	_apply()
