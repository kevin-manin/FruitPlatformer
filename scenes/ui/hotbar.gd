extends CanvasLayer

@onready var slots: HBoxContainer = $Slots

func refresh(fruits: Array[Fruit.Type], selected: int) -> void:
	for child in slots.get_children():
		child.queue_free()
	for i in fruits.size():
		var label := Label.new()
		label.text = "%d  %s" % [i + 1, Fruit.NAMES[fruits[i]]]
		if i == selected:
			label.text = "[ %s ]" % label.text
		else:
			label.modulate = Color(1, 1, 1, 0.45)
		slots.add_child(label)
