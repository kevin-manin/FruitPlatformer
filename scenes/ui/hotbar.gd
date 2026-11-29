extends CanvasLayer

const ICON_SIZE := 48

@onready var slots: HBoxContainer = $Slots
@onready var level_label: Label = $LevelName

func set_level_name(text: String) -> void:
	level_label.text = text

func refresh(fruits: Array[Fruit.Type], selected: int) -> void:
	for child in slots.get_children():
		child.queue_free()
	for i in fruits.size():
		var slot := VBoxContainer.new()
		var icon := TextureRect.new()
		icon.texture = Fruit.TEXTURES[fruits[i]]
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var label := Label.new()
		label.text = str(i + 1)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.add_child(icon)
		slot.add_child(label)
		if i != selected:
			slot.modulate = Color(1, 1, 1, 0.35)
		slots.add_child(slot)
