extends CharacterBody2D

@export var push_speed := 150.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var push_direction := 0.0

func push(direction: float) -> void:
	push_direction = direction

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = push_direction * push_speed
	push_direction = 0.0
	move_and_slide()

func get_press_weight() -> int:
	return 1
