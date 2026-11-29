extends Control

@onready var main_box: VBoxContainer = $Main
@onready var credits_box: VBoxContainer = $Credits

func _ready() -> void:
	PixelText.apply_tree(self)
	var background := TextureRect.new()
	background.texture = preload("res://assets/sprites/background/bg_basic.png")
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	move_child(background, $Background.get_index() + 1)
	var best := Label.new()
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best.add_theme_font_size_override("font_size", 28)
	best.add_theme_color_override("font_outline_color", Color.BLACK)
	best.add_theme_constant_override("outline_size", 8)
	if GameManager.best_time >= 0.0:
		PixelText.apply(best, "Meilleur temps : " + GameManager.format_time(GameManager.best_time))
	else:
		PixelText.apply(best, "Meilleur temps : aucun")
	main_box.add_child(best)
	main_box.move_child(best, 1)
	$Main/Start.pressed.connect(_on_start)
	$Main/Settings.pressed.connect(_on_settings)
	$SettingsPanel.closed.connect(_on_settings_closed)
	$Main/Credits.pressed.connect(_on_credits)
	$Main/Quit.pressed.connect(_on_quit)
	$Credits/Back.pressed.connect(_on_back)
	credits_box.hide()
	$Main/Start.grab_focus()

func _on_start() -> void:
	GameManager.restart_game()

func _on_settings() -> void:
	main_box.hide()
	$SettingsPanel.open()

func _on_settings_closed() -> void:
	main_box.show()
	$Main/Settings.grab_focus()

func _on_credits() -> void:
	main_box.hide()
	credits_box.show()
	$Credits/Back.grab_focus()

func _on_back() -> void:
	credits_box.hide()
	main_box.show()
	$Main/Credits.grab_focus()

func _on_quit() -> void:
	get_tree().quit()
