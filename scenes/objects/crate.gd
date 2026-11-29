extends CharacterBody2D

@export var push_speed := 150.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var push_direction := 0.0
var slide_direction := 0.0

func push(direction: float) -> void:
	push_direction = direction

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	velocity.x = push_direction * push_speed
	push_direction = 0.0
	var character := _character_below()
	if character:
		if slide_direction == 0.0:
			slide_direction = 1.0 if global_position.x >= character.global_position.x else -1.0
		elif is_on_wall():
			slide_direction = -slide_direction
		velocity.x = slide_direction * push_speed
	else:
		slide_direction = 0.0
	move_and_slide()

func _character_below() -> Node:
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var other := col.get_collider()
		if col.get_normal().y < -0.7 and other and other.has_method("try_eat"):
			return other
	return null

func get_press_weight() -> int:
	return 1
