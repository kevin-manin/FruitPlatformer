extends CharacterBody2D

const BASE_SIZE := Vector2(32, 48)
const SIZE_SCALE := {
	Fruit.Size.NORMAL: 1.0,
	Fruit.Size.BIG: 2.0,
	Fruit.Size.SMALL: 0.5,
}

@export var color := Color.WHITE
@export var start_frozen := false
@export var normal_speed := 300.0
@export var normal_jump := -450.0
@export var small_speed := 420.0
@export var small_jump := -350.0
@export var big_speed := 150.0
@export var bounce_factor := 0.8
@export var min_bounce := 150.0

var frozen := false
var fruit_effect: Fruit.Type = Fruit.Type.APPLE
var size: Fruit.Size = Fruit.Size.NORMAL
var shake_tween: Tween
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var body_rect: ColorRect = $ColorRect
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	collision.shape = collision.shape.duplicate()
	body_rect.color = color
	_apply_size(size)
	if start_frozen:
		freeze(Fruit.Type.APPLE)

func try_eat(fruit: Fruit.Type) -> bool:
	var new_size: Fruit.Size = Fruit.SIZE_OF[fruit]
	var offset = _find_room(new_size)
	if offset == null:
		_shake()
		Sfx.play("refused")
		return false
	position.x += offset
	var old_factor: float = SIZE_SCALE[size]
	freeze(fruit)
	var new_factor: float = SIZE_SCALE[size]
	Sfx.play("eat")
	Sfx.play("freeze")
	if new_factor > old_factor:
		Sfx.play("grow")
	elif new_factor < old_factor:
		Sfx.play("shrink")
	return true

func freeze(fruit: Fruit.Type) -> void:
	frozen = true
	fruit_effect = fruit
	_apply_size(Fruit.SIZE_OF[fruit])
	body_rect.modulate = Color(0.5, 0.5, 0.5)

func unfreeze() -> void:
	frozen = false
	Sfx.play("unfreeze")
	body_rect.modulate = Color.WHITE

func is_bouncy() -> bool:
	return frozen and fruit_effect == Fruit.Type.ORANGE

func get_press_weight() -> int:
	match size:
		Fruit.Size.BIG:
			return 2
		Fruit.Size.SMALL:
			return 0
	return 1

func _physics_process(delta: float) -> void:
	if frozen:
		if fruit_effect != Fruit.Type.APPLE:
			velocity.x = 0.0
			if not is_on_floor():
				velocity.y += gravity * delta
			move_and_slide()
		return

	var speed := normal_speed
	var jump := normal_jump
	match size:
		Fruit.Size.BIG:
			speed = big_speed
			jump = 0.0
		Fruit.Size.SMALL:
			speed = small_speed
			jump = small_jump

	if not is_on_floor():
		velocity.y += gravity * delta
	if jump != 0.0 and Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump
		Sfx.play("jump")
	velocity.x = Input.get_axis("move_left", "move_right") * speed

	var fall_speed := velocity.y
	var was_on_floor := is_on_floor()
	move_and_slide()
	if not was_on_floor and is_on_floor() and fall_speed > 100.0:
		Sfx.play("land")
	_check_bounce(fall_speed)
	_push_crates()

func _check_bounce(fall_speed: float) -> void:
	if fall_speed <= 0.0:
		return
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var other := col.get_collider()
		if col.get_normal().y < -0.7 and other.has_method("is_bouncy") and other.is_bouncy():
			var bounce := fall_speed * bounce_factor
			if bounce >= min_bounce:
				velocity.y = -bounce
				Sfx.play("bounce")
			return

func _push_crates() -> void:
	var direction := Input.get_axis("move_left", "move_right")
	if direction == 0.0:
		return
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var normal := col.get_normal()
		var other := col.get_collider()
		if absf(normal.x) > 0.7 and signf(-normal.x) == signf(direction) and other.has_method("push"):
			other.push(direction)

func _dims(s: Fruit.Size) -> Vector2:
	var factor: float = SIZE_SCALE[s]
	return BASE_SIZE * factor

func _apply_size(new_size: Fruit.Size) -> void:
	size = new_size
	var dims := _dims(new_size)
	(collision.shape as RectangleShape2D).size = dims
	collision.position = Vector2(0, -dims.y / 2.0)
	body_rect.position = Vector2(-dims.x / 2.0, -dims.y)
	body_rect.size = dims

func _find_room(new_size: Fruit.Size):
	var new_factor: float = SIZE_SCALE[new_size]
	var old_factor: float = SIZE_SCALE[size]
	if new_factor <= old_factor:
		return 0.0
	var dims := _dims(new_size)
	var half_extra := (dims.x - _dims(size).x) / 2.0
	for offset in [0.0, -half_extra, half_extra]:
		if _is_free(dims, offset):
			return offset
	return null

func _is_free(dims: Vector2, offset: float) -> bool:
	var shape := RectangleShape2D.new()
	shape.size = dims - Vector2(2, 2)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position + Vector2(offset, -dims.y / 2.0 - 1.0))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _shake() -> void:
	if shake_tween:
		shake_tween.kill()
	var base_x := -_dims(size).x / 2.0
	shake_tween = create_tween()
	for x in [4.0, -4.0, 3.0, -3.0, 0.0]:
		shake_tween.tween_property(body_rect, "position:x", base_x + x, 0.04)
