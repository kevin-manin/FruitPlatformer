extends Area2D

const DISPLAY_SIZE := 32.0
const TEXTURES := {
	"E": preload("res://assets/sprites/logo epitech/Epitech E.png"),
	"P": preload("res://assets/sprites/logo epitech/Epitech P.png"),
	"I": preload("res://assets/sprites/logo epitech/Epitech I.png"),
	"T": preload("res://assets/sprites/logo epitech/Epitech T.png"),
	"C": preload("res://assets/sprites/logo epitech/Epitech C.png"),
	"H": preload("res://assets/sprites/logo epitech/Epitech H.png"),
}

var collected := false

@onready var sprite: Sprite2D = $Sprite
@onready var label: Label = $Label

func _ready() -> void:
	var letter: String = GameManager.letter_for(get_tree().current_scene.scene_file_path)
	if TEXTURES.has(letter):
		var texture: Texture2D = TEXTURES[letter]
		sprite.texture = texture
		sprite.scale = Vector2.ONE * DISPLAY_SIZE / maxf(texture.get_width(), texture.get_height())
		label.hide()
	else:
		label.text = letter
	body_entered.connect(_on_body_entered)
	var tween := create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -10.0, 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", -2.0, 0.7).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node) -> void:
	if collected or not body.has_method("try_eat"):
		return
	collected = true
	Sfx.play("letter")
	var level := get_tree().current_scene
	if level.has_method("complete_level"):
		level.complete_level()
	hide()
