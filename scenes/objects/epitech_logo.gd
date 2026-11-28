extends Area2D

const DISPLAY_WIDTH := 224.0

var done := false

@onready var sprite: Sprite2D = $Sprite

func _ready() -> void:
	var factor := DISPLAY_WIDTH / sprite.texture.get_width()
	sprite.scale = Vector2(factor, factor)
	sprite.position = Vector2(0, -sprite.texture.get_height() * factor / 2.0)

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
