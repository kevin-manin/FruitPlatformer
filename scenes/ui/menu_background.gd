extends Node2D

const GROUND_Y := 672.0
const SWAP_TIME := 3.5
const SKINS := [
	preload("res://assets/sprites/characters/man 1.png"),
	preload("res://assets/sprites/characters/man 2.png"),
]
const WALK_SHEETS := [
	preload("res://assets/sprites/characters/man-1-v3-sheet.png"),
	preload("res://assets/sprites/characters/man-2-v4-sheet.png"),
]
const TILESET := preload("res://assets/sprites/tileset/stone_tileset.tres")
const FRUITS := [Fruit.Type.APPLE, Fruit.Type.ORANGE, Fruit.Type.WATERMELON, Fruit.Type.BLUEBERRY]

var walkers: Array[MenuWalker] = []
var active := 0
var last_fruit: Fruit.Type = Fruit.Type.APPLE

func _ready() -> void:
	_build_ground()
	for i in 2:
		var walker := MenuWalker.new()
		walker.setup(SKINS[i], WALK_SHEETS[i])
		walker.ground_y = GROUND_Y
		walker.position = Vector2(400.0 if i == 0 else 880.0, GROUND_Y)
		add_child(walker)
		walkers.append(walker)
	walkers[0].partner = walkers[1]
	walkers[1].partner = walkers[0]
	walkers[1].direction = -1.0
	walkers[1].eat(Fruit.Type.APPLE, false)
	var swap_timer := Timer.new()
	swap_timer.wait_time = SWAP_TIME
	swap_timer.autostart = true
	swap_timer.timeout.connect(_swap)
	add_child(swap_timer)

func _build_ground() -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = TILESET
	layer.collision_enabled = false
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for x in range(-1, 41):
		layer.set_cell(Vector2i(x, 21), 0, Vector2i(1, 0))
		layer.set_cell(Vector2i(x, 22), 0, Vector2i(1, 1))
	add_child(layer)

func _swap() -> void:
	var choices := FRUITS.filter(func(f): return f != last_fruit)
	last_fruit = choices.pick_random()
	walkers[active].eat(last_fruit)
	active = 1 - active
	walkers[active].unfreeze()
