extends Area2D

var done := false

@onready var label: Label = $Label

func _ready() -> void:
	label.text = GameManager.WORD

func _physics_process(_delta: float) -> void:
	if done:
		return
	var count := 0
	for body in get_overlapping_bodies():
		if body.has_method("try_eat"):
			count += 1
	if count >= 2:
		done = true
		var level := get_tree().current_scene
		if level.has_method("finish"):
			level.finish()
