extends Node2D

@onready var players := [$Player1, $Player2]
var current := 0

func _ready() -> void:
	_update_active()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch"):
		current = 1 - current
		_update_active()
	elif event.is_action_pressed("restart"):
		get_tree().reload_current_scene()

func _update_active() -> void:
	for i in players.size():
		players[i].set_active(i == current)
