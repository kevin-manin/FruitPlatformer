@tool
class_name PressurePlate
extends Area2D

signal pressed_changed(pressed: bool)

@export var big := false:
	set(value):
		big = value
		_update_visual()

var pressed := false

const TEXTURE_UP := preload("res://assets/sprites/tileset/pressure_plate_up.png")
const TEXTURE_DOWN := preload("res://assets/sprites/tileset/pressure_plate_down.png")

@onready var sprite: Sprite2D = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	collision.shape = collision.shape.duplicate()
	_update_visual()

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var required := 2 if big else 1
	var now := false
	for body in get_overlapping_bodies():
		if body.has_method("get_press_weight") and body.get_press_weight() >= required:
			now = true
			break
	if now != pressed:
		pressed = now
		Sfx.play("plate_press" if pressed else "plate_release")
		_update_visual()
		pressed_changed.emit(pressed)

func _update_visual() -> void:
	if not is_node_ready():
		return
	var width := 64.0 if big else 32.0
	var texture: Texture2D = TEXTURE_DOWN if pressed else TEXTURE_UP
	var size := texture.get_size()
	sprite.texture = texture
	sprite.scale = Vector2(width / size.x, 32.0 / size.y)
	sprite.position = Vector2(-width / 2.0, -32.0)
	(collision.shape as RectangleShape2D).size = Vector2(width - 4.0, 10.0)
	collision.position = Vector2(0, -5)
