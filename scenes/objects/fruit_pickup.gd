@tool
extends Area2D

const COLORS := {
	Fruit.Type.APPLE: Color(0.4, 0.8, 0.3),
	Fruit.Type.ORANGE: Color(1.0, 0.6, 0.1),
	Fruit.Type.WATERMELON: Color(0.95, 0.4, 0.5),
	Fruit.Type.BLUEBERRY: Color(0.45, 0.35, 0.9),
}

@export var type: Fruit.Type = Fruit.Type.APPLE:
	set(value):
		type = value
		_update_visual()

@onready var rect: ColorRect = $ColorRect

func _ready() -> void:
	_update_visual()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if not body.has_method("try_eat"):
		return
	var level := get_tree().current_scene
	Sfx.play("fruit_unlock")
	if level.has_method("unlock_fruit"):
		level.unlock_fruit(type)
	queue_free()

func _update_visual() -> void:
	if not is_node_ready():
		return
	rect.color = COLORS[type]
