extends Node

const WORD := "EPITECH"

@export var levels: Array[PackedScene] = []
@export var final_level: PackedScene
@export var end_screen: PackedScene = preload("res://scenes/ui/end_screen.tscn")
@export var starting_fruits: Array[Fruit.Type] = [Fruit.Type.APPLE]

var unlocked_fruits: Array[Fruit.Type] = []
var letters: Array[String] = []
var in_progress := false

func fruits_for_level(level_path: String, debug_fruits: Array[Fruit.Type]) -> Array[Fruit.Type]:
	if not in_progress:
		in_progress = true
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

func finish_game() -> void:
	get_tree().change_scene_to_packed.call_deferred(end_screen)

func restart_game() -> void:
	letters.clear()
	unlocked_fruits.clear()
	in_progress = false
	if not levels.is_empty():
		get_tree().change_scene_to_packed.call_deferred(levels[0])

func level_index(level_path: String) -> int:
	for i in levels.size():
		if levels[i] and levels[i].resource_path == level_path:
			return i
	return -1

func letter_for(level_path: String) -> String:
	var index := level_index(level_path)
	if index >= 0 and index < WORD.length():
		return WORD[index]
	return "?"
