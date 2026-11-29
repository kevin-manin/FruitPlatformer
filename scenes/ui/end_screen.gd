extends Control

func _ready() -> void:
	GameManager.timer_label.hide()
	PixelText.apply($Box/Title, "Bravo, vous êtes redevenus normaux !")
	PixelText.apply($Box/Subtitle, "Temps final")
	$Box/Time.text = GameManager.format_time(GameManager.elapsed)
	if GameManager.new_record:
		var record := Label.new()
		record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		record.add_theme_font_size_override("font_size", 36)
		record.add_theme_color_override("font_color", Color(0.4, 1, 0.5))
		PixelText.apply(record, "Nouveau record !")
		$Box.add_child(record)
		$Box.move_child(record, $Box/Time.get_index() + 1)
		var tween := record.create_tween().set_loops()
		tween.tween_property(record, "scale", Vector2(1.08, 1.08), 0.5)
		tween.tween_property(record, "scale", Vector2.ONE, 0.5)
		record.resized.connect(func(): record.pivot_offset = record.size / 2.0)
	PixelText.apply($Box/Menu, $Box/Menu.text)
	$Box/Menu.pressed.connect(GameManager.go_to_menu)
	$Box/Menu.grab_focus()
