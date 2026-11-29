class_name MenuWalker
extends Sprite2D

const GRAVITY := 980.0
const ICON_SIZE := 28.0
const DIMS := {
	Fruit.Size.NORMAL: Vector2(32, 48),
	Fruit.Size.BIG: Vector2(64, 128),
	Fruit.Size.SMALL: Vector2(16, 24),
}
const SPEEDS := {
	Fruit.Size.NORMAL: 140.0,
	Fruit.Size.BIG: 70.0,
	Fruit.Size.SMALL: 200.0,
}
const JUMPS := {
	Fruit.Size.NORMAL: -450.0,
	Fruit.Size.BIG: 0.0,
	Fruit.Size.SMALL: -350.0,
}

var idle_texture: Texture2D
var walk_sheet: Texture2D
var walk_frames := 8
var walk_fps := 12.0
var screen_left := 20.0
var screen_right := 1260.0
var ground_y := 672.0
var partner: MenuWalker
var frozen := false
var fruit_effect: Fruit.Type = Fruit.Type.APPLE
var size: Fruit.Size = Fruit.Size.NORMAL
var direction := 1.0
var velocity_y := 0.0
var jump_cooldown := 1.5
var idle_region := Rect2()
var walk_region := Rect2()
var frame_height := 0.0
var anim_time := 0.0
var fx_tween: Tween
var icon_regions := {}

func setup(idle: Texture2D, sheet: Texture2D) -> void:
	idle_texture = idle
	walk_sheet = sheet
	region_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	idle_region = Rect2(idle.get_image().get_used_rect())
	frame_height = sheet.get_height() / float(walk_frames)
	var image := sheet.get_image()
	for i in walk_frames:
		var rect := Rect2i(0, int(i * frame_height), sheet.get_width(), int(frame_height))
		var used := image.get_region(rect).get_used_rect()
		if used.size == Vector2i.ZERO:
			continue
		walk_region = Rect2(used) if walk_region.size == Vector2.ZERO else walk_region.merge(Rect2(used))
	_show(idle_texture, idle_region)

func get_dims() -> Vector2:
	var dims: Vector2 = DIMS[size]
	return dims

func eat(fruit: Fruit.Type, show_icon := true) -> void:
	if show_icon:
		_pop_icon(fruit)
	frozen = true
	fruit_effect = fruit
	size = Fruit.SIZE_OF[fruit]
	modulate = Color(0.5, 0.5, 0.5)
	_show(idle_texture, idle_region)
	_keep_on_screen()
	var base := scale
	if fx_tween:
		fx_tween.kill()
	fx_tween = create_tween()
	fx_tween.tween_property(self, "scale", Vector2(base.x * 1.15, base.y * 0.85), 0.08)
	fx_tween.tween_property(self, "scale", base, 0.12)

func unfreeze() -> void:
	frozen = false
	modulate = Color.WHITE
	jump_cooldown = randf_range(0.6, 2.0)

func _process(delta: float) -> void:
	if frozen:
		if fruit_effect != Fruit.Type.APPLE:
			_fall(delta)
		return
	jump_cooldown -= delta
	if _on_floor() and jump_cooldown <= 0.0:
		jump_cooldown = randf_range(1.0, 3.0)
		velocity_y = JUMPS[size]
	_fall(delta)
	_walk(delta)
	_animate(delta)

func _on_floor() -> bool:
	return position.y >= ground_y and velocity_y >= 0.0

func _fall(delta: float) -> void:
	if _on_floor():
		position.y = ground_y
		velocity_y = 0.0
		return
	velocity_y += GRAVITY * delta
	position.y = minf(position.y + velocity_y * delta, ground_y)
	if position.y >= ground_y:
		velocity_y = 0.0

func _walk(delta: float) -> void:
	var speed: float = SPEEDS[size]
	var half := get_dims().x / 2.0
	var next_x := position.x + direction * speed * delta
	if next_x < screen_left + half or next_x > screen_right - half or _blocked(next_x):
		direction = -direction
		next_x = position.x
	position.x = next_x
	flip_h = direction < 0.0

func _blocked(next_x: float) -> bool:
	if partner == null:
		return false
	var gap := partner.position.x - next_x
	var min_gap := (get_dims().x + partner.get_dims().x) / 2.0 + 4.0
	var overlap_y := position.y > partner.position.y - partner.get_dims().y and partner.position.y > position.y - get_dims().y
	return overlap_y and absf(gap) < min_gap and signf(gap) == direction

func _keep_on_screen() -> void:
	var half := get_dims().x / 2.0
	position.x = clampf(position.x, screen_left + half, screen_right - half)

func _animate(delta: float) -> void:
	if walk_region.size == Vector2.ZERO:
		_show(idle_texture, idle_region)
		return
	var index := int(walk_frames / 2.0)
	if _on_floor():
		anim_time += delta * walk_fps * SPEEDS[size] / SPEEDS[Fruit.Size.NORMAL]
		index = int(anim_time) % walk_frames
	_show(walk_sheet, Rect2(walk_region.position + Vector2(0, index * frame_height), walk_region.size))

func _show(tex: Texture2D, rect: Rect2) -> void:
	texture = tex
	region_rect = rect
	var factor := get_dims().y / rect.size.y
	scale = Vector2(factor, factor)
	offset = Vector2(0, -rect.size.y / 2.0)

func _pop_icon(fruit: Fruit.Type) -> void:
	var tex: Texture2D = Fruit.TEXTURES[fruit]
	if not icon_regions.has(fruit):
		icon_regions[fruit] = Rect2(tex.get_image().get_used_rect())
	var region: Rect2 = icon_regions[fruit]
	var icon := Sprite2D.new()
	icon.texture = tex
	icon.region_enabled = true
	icon.region_rect = region
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var factor := ICON_SIZE / maxf(region.size.x, region.size.y)
	icon.scale = Vector2(factor, factor)
	icon.position = position + Vector2(0, -get_dims().y - 20.0)
	get_parent().add_child(icon)
	var tween := icon.create_tween().set_parallel()
	tween.tween_property(icon, "position:y", icon.position.y - 30.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(icon, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tween.chain().tween_callback(icon.queue_free)
