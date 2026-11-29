extends CanvasLayer

@onready var resume_button: Button = $Root/Box/Resume

func _ready() -> void:
	hide()
	$Root/Box/Resume.pressed.connect(resume)
	$Root/Box/Restart.pressed.connect(_on_restart)
	$Root/Box/Quit.pressed.connect(_on_quit)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if visible:
			resume()
		else:
			open()

func open() -> void:
	show()
	get_tree().paused = true
	resume_button.grab_focus()

func resume() -> void:
	get_viewport().gui_release_focus()
	hide()
	get_tree().paused = false

func _on_restart() -> void:
	get_tree().paused = false
	Sfx.play("restart")
	get_tree().reload_current_scene()

func _on_quit() -> void:
	GameManager.go_to_menu()
