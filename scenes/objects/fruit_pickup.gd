@tool
extends Area2D

const DISPLAY_SIZE := 32.0

@export var type: Fruit.Type = Fruit.Type.APPLE:
	set(value):
		type = value
		_update_visual()

@onready var sprite: Sprite2D = $Sprite

func _ready() -> void:
	_update_visual()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		_remove_if_owned.call_deferred()
		var tween := create_tween().set_loops()
		tween.tween_property(sprite, "position:y", -4.0, 0.6).set_trans(Tween.TRANS_SINE)
		tween.tween_property(sprite, "position:y", 4.0, 0.6).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node) -> void:
	if not body.has_method("try_eat"):
		return
	var level := get_tree().current_scene
	Sfx.play("fruit_unlock")
	if level.has_method("unlock_fruit"):
		level.unlock_fruit(type, body)
	queue_free()

func _remove_if_owned() -> void:
	var level := get_tree().current_scene
	if level and "unlocked_fruits" in level and level.unlocked_fruits.has(type):
		queue_free()

func _update_visual() -> void:
	if not is_node_ready():
		return
	var texture: Texture2D = Fruit.TEXTURES[type]
	sprite.texture = texture
	var largest := maxf(texture.get_width(), texture.get_height())
	sprite.scale = Vector2.ONE * DISPLAY_SIZE / largest
