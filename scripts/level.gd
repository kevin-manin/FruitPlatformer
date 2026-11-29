extends Node2D

@export var debug_fruits: Array[Fruit.Type] = []
@export var story_intro := false
@export var final_intro := false

const SKINS := [
	preload("res://assets/sprites/characters/man 1.png"),
	preload("res://assets/sprites/characters/man 2.png"),
]
const BACKGROUND := preload("res://assets/sprites/background/bg_basic.png")
const WALK_SHEETS := [
	preload("res://assets/sprites/characters/man-1-v3-sheet.png"),
	preload("res://assets/sprites/characters/man-2-v4-sheet.png"),
]

@onready var players := [$Player1, $Player2]
var unlocked_fruits: Array[Fruit.Type] = []
var selections := [0, 0]
var hotbar: CanvasLayer
var finished := false
var tip: CanvasLayer
var story := false
var bubbles := {}
var waiting_eat := false
var dialogue_active := false
var skipping := false
var skip_hint: CanvasLayer
var flash: CanvasLayer
var prompt: CanvasLayer

func _ready() -> void:
	for i in players.size():
		if players[i].texture == null:
			players[i].set_texture(SKINS[i])
		if players[i].walk_sheet == null:
			players[i].set_walk_sheet(WALK_SHEETS[i])
	unlocked_fruits = GameManager.fruits_for_level(scene_file_path, debug_fruits)
	_add_background()
	hotbar = preload("res://scenes/ui/hotbar.tscn").instantiate()
	add_child(hotbar)
	hotbar.set_level_name(GameManager.level_name(scene_file_path))
	add_child(preload("res://scenes/ui/pause_menu.tscn").instantiate())
	tip = preload("res://scenes/ui/tip.tscn").instantiate()
	add_child(tip)
	if story_intro and GameManager.first_time("story"):
		story = true
		GameManager.stop_timer()
		unlocked_fruits.clear()
		_refresh_hotbar()
		for player in players:
			player.unfreeze()
		_play_intro()
		return
	_refresh_hotbar()
	GameManager.start_timer()
	if not players[0].frozen and not players[1].frozen:
		players[1].freeze(Fruit.Type.APPLE)
	_show_rules()
	for fruit in unlocked_fruits:
		_explain(fruit)
	if final_intro and GameManager.first_time("final_story"):
		_play_final()

func _play_final() -> void:
	_begin_dialogue()
	_lock(true)
	await wait(0.6)
	await say(players[0], "On a rassemblé toutes les lettres du saint logo Epitech !", 3.0)
	await say(players[1], "Il ne reste plus qu'à monter dessus tous les deux !", 3.0)
	await say(players[0], "Et on redeviendra enfin normaux !", 2.5)
	_lock(false)
	_end_dialogue()

func _add_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	var image := TextureRect.new()
	image.texture = BACKGROUND
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(image)
	add_child(layer)

func _show_rules() -> void:
	if GameManager.level_index(scene_file_path) == 0 and GameManager.first_time("intro"):
		tip.add("Bienvenue !", "Tu contrôles deux amis, mais un seul bouge à la fois. Manger un fruit (E) fige celui qui mange et réveille l'autre.\n\nChoisis ton fruit avec 1 à 4.\nR pour recommencer le niveau, Échap pour la pause.")

func _play_intro() -> void:
	_begin_dialogue()
	_lock(true)
	await wait(0.6)
	await say(players[0], "On part en balade ?", 2.2)
	await say(players[1], "Toujours ensemble, comme d'hab !", 2.2)
	_lock(false)
	_end_dialogue()

func _play_apple(eater: Node, other: Node) -> void:
	_begin_dialogue()
	_lock(true)
	await say(eater, "Miam… Hé ! Je ne peux plus bouger !", 2.5)
	await say(other, "Tu es figé ? Laisse-moi goûter à ce fruit aussi !", 2.5)
	_end_dialogue()
	_show_prompt("Appuie sur E pour manger la pomme")
	waiting_eat = true

func _after_story_eat(freed: Node, frozen_one: Node) -> void:
	waiting_eat = false
	_hide_prompt()
	_begin_dialogue()
	_lock(true)
	await say(freed, "Oh ! Je peux de nouveau bouger !", 2.5)
	await say(frozen_one, "Oh non, c'est moi qui suis figé maintenant !", 2.5)
	await say(freed, "Il faut retrouver le saint logo Epitech pour redevenir normaux !", 3.0)
	_lock(false)
	_end_dialogue()
	_show_rules()
	_explain(Fruit.Type.APPLE)
	GameManager.start_timer()

func _begin_dialogue() -> void:
	dialogue_active = true
	skipping = false
	if skip_hint == null:
		skip_hint = CanvasLayer.new()
		skip_hint.layer = 5
		var label := Label.new()
		PixelText.apply(label, "E pour passer")
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 6)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		label.offset_left = -300
		label.offset_right = -16
		label.offset_top = 52
		label.offset_bottom = 80
		skip_hint.add_child(label)
		add_child(skip_hint)
	skip_hint.show()

func _end_dialogue() -> void:
	dialogue_active = false
	skipping = false
	for bubble in bubbles.values():
		if is_instance_valid(bubble):
			bubble.queue_free()
	bubbles.clear()
	if skip_hint:
		skip_hint.hide()

func wait(duration: float) -> void:
	var end := Time.get_ticks_msec() + int(duration * 1000.0)
	while Time.get_ticks_msec() < end and not skipping:
		await get_tree().process_frame

func story_locked() -> bool:
	return players[0].locked and not waiting_eat

func _lock(value: bool) -> void:
	for player in players:
		player.locked = value

func _show_prompt(text: String) -> void:
	prompt = _banner(text)
	var label: Label = prompt.get_child(0)
	var tween := label.create_tween().set_loops()
	tween.tween_property(label, "modulate:a", 0.4, 0.6)
	tween.tween_property(label, "modulate:a", 1.0, 0.6)

func _banner(text: String) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 5
	var label := Label.new()
	PixelText.apply(label, text)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 300
	label.offset_bottom = 340
	layer.add_child(label)
	add_child(layer)
	return layer

func _flash(text: String) -> void:
	if flash:
		flash.queue_free()
	var layer := _banner(text)
	flash = layer
	var label: Label = layer.get_child(0)
	label.add_theme_color_override("font_color", Color(1, 0.55, 0.45))
	var tween := label.create_tween()
	tween.tween_interval(1.2)
	tween.tween_property(label, "modulate:a", 0.0, 0.4)
	tween.tween_callback(layer.queue_free)

func _hide_prompt() -> void:
	if prompt:
		prompt.queue_free()
		prompt = null

func say(player: Node2D, text: String, duration: float) -> void:
	if skipping:
		return
	if bubbles.has(player) and is_instance_valid(bubbles[player]):
		bubbles[player].queue_free()
	var bubble := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.95)
	style.border_color = Color(0.1, 0.1, 0.1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	bubble.add_theme_stylebox_override("panel", style)
	var label := Label.new()
	PixelText.apply(label, text)
	label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	label.add_theme_font_size_override("font_size", 16)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(180, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble.add_child(label)
	bubble.z_index = 10
	bubble.modulate.a = 0.0
	player.add_child(bubble)
	bubbles[player] = bubble
	await get_tree().process_frame
	if not is_instance_valid(bubble):
		return
	bubble.position = Vector2(-bubble.size.x / 2.0, -player.get_node("CollisionShape2D").shape.size.y - bubble.size.y - 12.0)
	bubble.modulate.a = 1.0
	Sfx.play("select")
	if dialogue_active:
		await wait(duration)
	else:
		await get_tree().create_timer(duration).timeout
	if is_instance_valid(bubble):
		bubble.queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("eat"):
		if dialogue_active:
			skipping = true
			return
		eat()
	elif event.is_action_pressed("restart"):
		Sfx.play("restart")
		get_tree().reload_current_scene()
	else:
		for i in unlocked_fruits.size():
			var action := "fruit_%d" % (i + 1)
			if InputMap.has_action(action) and event.is_action_pressed(action):
				selections[_active_index()] = i
				Sfx.play("select")
				_refresh_hotbar()

func unlock_fruit(fruit: Fruit.Type, by: Node = null) -> void:
	if not unlocked_fruits.has(fruit):
		unlocked_fruits.append(fruit)
	var index := unlocked_fruits.find(fruit)
	var picker: int = players.find(by) if by in players else _active_index()
	selections[picker] = index
	_refresh_hotbar()
	if story and fruit == Fruit.Type.APPLE and by in players:
		story = false
		by.freeze(Fruit.Type.APPLE)
		_play_apple(by, players[1] if by == players[0] else players[0])
		return
	_explain(fruit)

func _active_index() -> int:
	return 1 if players[0].frozen and not players[1].frozen else 0

func _selected() -> int:
	return clampi(selections[_active_index()], 0, maxi(unlocked_fruits.size() - 1, 0))

func _refresh_hotbar() -> void:
	hotbar.refresh(unlocked_fruits, _selected())

func _explain(fruit: Fruit.Type) -> void:
	if GameManager.first_time("fruit_%d" % fruit):
		tip.add(Fruit.NAMES[fruit], Fruit.DESCRIPTIONS[fruit], Fruit.TEXTURES[fruit])

func complete_level() -> void:
	GameManager.complete_level(scene_file_path, unlocked_fruits)

func finish() -> void:
	finished = true
	GameManager.stop_timer()
	GameManager.record_time()
	Sfx.play("victory")
	if final_intro:
		say(players[0], "On peut bouger tous les deux !", 2.0)
		say(players[1], "Enfin redevenus normaux !", 2.0)
	for player in players:
		player.unfreeze()
	await get_tree().create_timer(2.0).timeout
	GameManager.finish_game()

func eat() -> void:
	if finished or unlocked_fruits.is_empty():
		return
	if story_locked():
		return
	var mover = players[0] if not players[0].frozen else players[1]
	var other = players[1] if mover == players[0] else players[0]
	var fruit: Fruit.Type = unlocked_fruits[_selected()]
	if not mover.try_eat(fruit):
		var growing: bool = Fruit.SIZE_OF[fruit] == Fruit.Size.BIG or (mover.size == Fruit.Size.SMALL and Fruit.SIZE_OF[fruit] == Fruit.Size.NORMAL)
		_flash("Pas assez de place pour grandir !" if growing else "Pas assez de place !")
		return
	other.unfreeze()
	_refresh_hotbar()
	if waiting_eat:
		_after_story_eat(other, mover)
