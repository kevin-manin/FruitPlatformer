extends CanvasLayer

@onready var icon: TextureRect = $Root/Panel/Box/Header/Icon
@onready var title: Label = $Root/Panel/Box/Header/Title
@onready var body: Label = $Root/Panel/Box/Body
@onready var ok_button: Button = $Root/Panel/Box/Ok

var queue: Array[Dictionary] = []

func _ready() -> void:
	hide()
	ok_button.pressed.connect(_next)
	PixelText.apply(ok_button, ok_button.text)

func add(tip_title: String, text: String, texture: Texture2D = null) -> void:
	queue.append({"title": tip_title, "text": text, "texture": texture})
	if not visible:
		_next()

func _next() -> void:
	if queue.is_empty():
		get_viewport().gui_release_focus()
		hide()
		get_tree().paused = false
		return
	var tip: Dictionary = queue.pop_front()
	PixelText.apply(title, tip["title"])
	PixelText.apply(body, tip["text"])
	icon.texture = tip["texture"]
	icon.visible = tip["texture"] != null
	show()
	get_tree().paused = true
	ok_button.grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("eat") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_next()
