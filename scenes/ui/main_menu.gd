extends Control

@onready var main_box: VBoxContainer = $Main
@onready var credits_box: VBoxContainer = $Credits

func _ready() -> void:
	$Main/Start.pressed.connect(_on_start)
	$Main/Credits.pressed.connect(_on_credits)
	$Main/Quit.pressed.connect(_on_quit)
	$Credits/Back.pressed.connect(_on_back)
	credits_box.hide()
	$Main/Start.grab_focus()

func _on_start() -> void:
	GameManager.restart_game()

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
