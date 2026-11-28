@tool
class_name Wall
extends StaticBody2D

@export var size := Vector2(32, 96):
	set(value):
		size = value
		_update_shape()
@export var starts_open := false:
	set(value):
		starts_open = value
		_update_state()
@export var plates: Array[PressurePlate] = []

var is_open := false
var initialized := false

@onready var rect: ColorRect = $ColorRect
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	collision.shape = collision.shape.duplicate()
	_update_shape()
	if not Engine.is_editor_hint():
		for plate in plates:
			if plate:
				plate.pressed_changed.connect(_on_plate_changed)
	_update_state()
	initialized = true

func _on_plate_changed(_pressed: bool) -> void:
	_update_state()

func _update_state() -> void:
	if not is_node_ready():
		return
	var active := false
	if not Engine.is_editor_hint():
		for plate in plates:
			if plate and plate.pressed:
				active = true
				break
	var was_open := is_open
	is_open = starts_open != active
	if initialized and not Engine.is_editor_hint() and was_open != is_open:
		Sfx.play("wall_open" if is_open else "wall_close")
	collision.set_deferred("disabled", is_open)
	rect.color = Color(0.3, 0.3, 0.38, 0.25 if is_open else 1.0)

func _update_shape() -> void:
	if not is_node_ready():
		return
	(collision.shape as RectangleShape2D).size = size
	collision.position = Vector2(0, -size.y / 2.0)
	rect.position = Vector2(-size.x / 2.0, -size.y)
	rect.size = size
