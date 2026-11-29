extends Node2D

@export var debug_fruits: Array[Fruit.Type] = []

const SKINS := [
	preload("res://assets/sprites/characters/man 1.png"),
	preload("res://assets/sprites/characters/man 2.png"),
]
const WALK_SHEETS := [
	preload("res://assets/sprites/characters/man-1-v3-sheet.png"),
	preload("res://assets/sprites/characters/man-2-v4-sheet.png"),
]

@onready var players := [$Player1, $Player2]
var unlocked_fruits: Array[Fruit.Type] = []
var selected := 0
var hotbar: CanvasLayer
var finished := false

func _ready() -> void:
	for i in players.size():
		if players[i].texture == null:
			players[i].set_texture(SKINS[i])
		if players[i].walk_sheet == null:
			players[i].set_walk_sheet(WALK_SHEETS[i])
	unlocked_fruits = GameManager.fruits_for_level(scene_file_path, debug_fruits)
	hotbar = preload("res://scenes/ui/hotbar.tscn").instantiate()
	add_child(hotbar)
	add_child(preload("res://scenes/ui/pause_menu.tscn").instantiate())
	hotbar.refresh(unlocked_fruits, selected)
	if not players[0].frozen and not players[1].frozen:
		players[1].freeze(Fruit.Type.APPLE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("eat"):
		eat()
	elif event.is_action_pressed("restart"):
		Sfx.play("restart")
		get_tree().reload_current_scene()
	else:
		for i in unlocked_fruits.size():
			var action := "fruit_%d" % (i + 1)
			if InputMap.has_action(action) and event.is_action_pressed(action):
				selected = i
				Sfx.play("select")
				hotbar.refresh(unlocked_fruits, selected)

func unlock_fruit(fruit: Fruit.Type) -> void:
	if not unlocked_fruits.has(fruit):
		unlocked_fruits.append(fruit)
	selected = unlocked_fruits.find(fruit)
	hotbar.refresh(unlocked_fruits, selected)

func complete_level() -> void:
	GameManager.complete_level(scene_file_path, unlocked_fruits)

func finish() -> void:
	finished = true
	GameManager.stop_timer()
	Sfx.play("victory")
	for player in players:
		player.unfreeze()
	await get_tree().create_timer(2.0).timeout
	GameManager.finish_game()

func eat() -> void:
	if finished or unlocked_fruits.is_empty():
		return
	var mover = players[0] if not players[0].frozen else players[1]
	var other = players[1] if mover == players[0] else players[0]
	if mover.try_eat(unlocked_fruits[selected]):
		other.unfreeze()
