extends Node

const WORD := "EPITECH"

@export var levels: Array[PackedScene] = []
@export var final_level: PackedScene
@export var end_screen: PackedScene = preload("res://scenes/ui/end_screen.tscn")
@export_file("*.tscn") var main_menu := "res://scenes/ui/main_menu.tscn"
@export var starting_fruits: Array[Fruit.Type] = [Fruit.Type.APPLE]

var unlocked_fruits: Array[Fruit.Type] = []
var letters: Array[String] = []
var in_progress := false
var elapsed := 0.0
var timing := false
var timer_label: Label
var seen_tips: Array[String] = []
var best_time := -1.0
var full_run := false
var new_record := false

const SAVE_PATH := "user://save.cfg"

func _ready() -> void:
	_load_best()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	timer_label = Label.new()
	timer_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	timer_label.position.y = 8
	timer_label.add_theme_font_size_override("font_size", 28)
	timer_label.add_theme_color_override("font_outline_color", Color.BLACK)
	timer_label.add_theme_constant_override("outline_size", 8)
	timer_label.hide()
	layer.add_child(timer_label)

func _process(delta: float) -> void:
	if timing:
		elapsed += delta
	timer_label.text = format_time(elapsed)

func format_time(seconds: float) -> String:
	var minutes := int(seconds / 60.0)
	var secs := int(seconds) % 60
	var cents := int(seconds * 100.0) % 100
	return "%02d:%02d.%02d" % [minutes, secs, cents]

func fruits_for_level(level_path: String, debug_fruits: Array[Fruit.Type]) -> Array[Fruit.Type]:
	if not in_progress:
		in_progress = true
		elapsed = 0.0
		timing = true
		new_record = false
		full_run = level_index(level_path) == 0
		timer_label.show()
		if level_index(level_path) == 0:
			unlocked_fruits = starting_fruits.duplicate()
		else:
			unlocked_fruits = debug_fruits.duplicate()
	return unlocked_fruits.duplicate()

func complete_level(level_path: String, fruits: Array[Fruit.Type]) -> void:
	unlocked_fruits = fruits.duplicate()
	var index := level_index(level_path)
	letters.append(letter_for(level_path))
	var next := index + 1
	if index >= 0 and next < levels.size():
		get_tree().change_scene_to_packed.call_deferred(levels[next])
	elif index >= 0 and final_level:
		get_tree().change_scene_to_packed.call_deferred(final_level)
	else:
		get_tree().reload_current_scene.call_deferred()

func stop_timer() -> void:
	timing = false

func record_time() -> void:
	if not full_run:
		return
	full_run = false
	new_record = best_time < 0.0 or elapsed < best_time
	if new_record:
		best_time = elapsed
		var config := ConfigFile.new()
		config.set_value("records", "best_time", best_time)
		config.save(SAVE_PATH)

func _load_best() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_time = config.get_value("records", "best_time", -1.0)

func start_timer() -> void:
	timing = true

func finish_game() -> void:
	timing = false
	get_tree().change_scene_to_packed.call_deferred(end_screen)

func restart_game() -> void:
	seen_tips.clear()
	letters.clear()
	unlocked_fruits.clear()
	in_progress = false
	timing = false
	elapsed = 0.0
	if not levels.is_empty():
		get_tree().change_scene_to_packed.call_deferred(levels[0])

func go_to_menu() -> void:
	get_tree().paused = false
	seen_tips.clear()
	letters.clear()
	unlocked_fruits.clear()
	in_progress = false
	timing = false
	elapsed = 0.0
	timer_label.hide()
	get_tree().change_scene_to_file.call_deferred(main_menu)

func first_time(key: String) -> bool:
	if seen_tips.has(key):
		return false
	seen_tips.append(key)
	return true

func level_index(level_path: String) -> int:
	for i in levels.size():
		if levels[i] and levels[i].resource_path == level_path:
			return i
	return -1

func level_name(level_path: String) -> String:
	var index := level_index(level_path)
	if index >= 0:
		return "Niveau %d" % (index + 1)
	if final_level and final_level.resource_path == level_path:
		return "Niveau final"
	return "Niveau ?"

func letter_for(level_path: String) -> String:
	var index := level_index(level_path)
	if index >= 0 and index < WORD.length():
		return WORD[index]
	return "?"
