extends VBoxContainer

signal closed

@onready var master_slider: HSlider = $Master/Slider
@onready var music_slider: HSlider = $Music/Slider
@onready var sfx_slider: HSlider = $Sfx/Slider

func _ready() -> void:
	PixelText.apply_tree(self)
	master_slider.value = Sfx.master_level * 100.0
	music_slider.value = Sfx.music_level * 100.0
	sfx_slider.value = Sfx.sfx_level * 100.0
	master_slider.value_changed.connect(_on_changed)
	music_slider.value_changed.connect(_on_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	$Back.pressed.connect(close)

func open() -> void:
	show()
	master_slider.grab_focus()

func _on_changed(_value: float) -> void:
	Sfx.set_levels(master_slider.value / 100.0, music_slider.value / 100.0, sfx_slider.value / 100.0)

func _on_sfx_changed(value: float) -> void:
	_on_changed(value)
	Sfx.play("select")

func close() -> void:
	Sfx.save_settings()
	hide()
	closed.emit()
