extends CanvasLayer

@onready var resume_button: Button = $Root/Box/Resume

func _ready() -> void:
	PixelText.apply_tree(self)
	hide()
	$Root/Box/Resume.pressed.connect(resume)
	$Root/Box/Restart.pressed.connect(_on_restart)
	$Root/Box/Settings.pressed.connect(_on_settings)
	$Root/SettingsPanel.closed.connect(_on_settings_closed)
	$Root/Box/Quit.pressed.connect(_on_quit)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused and not visible:
			return
		get_viewport().set_input_as_handled()
		if $Root/SettingsPanel.visible:
			$Root/SettingsPanel.close()
		elif visible:
			resume()
		else:
			open()

func open() -> void:
	show()
	$Root/Box.show()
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

func _on_settings() -> void:
	$Root/Box.hide()
	$Root/SettingsPanel.open()

func _on_settings_closed() -> void:
	$Root/Box.show()
	$Root/Box/Settings.grab_focus()
