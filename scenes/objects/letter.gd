extends Area2D

var collected := false

@onready var label: Label = $Label

func _ready() -> void:
	label.text = GameManager.letter_for(get_tree().current_scene.scene_file_path)
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if collected or not body.has_method("try_eat"):
		return
	collected = true
	Sfx.play("letter")
	var level := get_tree().current_scene
	if level.has_method("complete_level"):
		level.complete_level()
	hide()
