extends Control

func _ready() -> void:
	GameManager.timer_label.hide()
	PixelText.apply($Box/Title, "Bravo, vous êtes redevenus normaux !")
	PixelText.apply($Box/Subtitle, "Temps final")
	$Box/Time.text = GameManager.format_time(GameManager.elapsed)
	$Box/Menu.pressed.connect(GameManager.go_to_menu)
	$Box/Menu.grab_focus()
