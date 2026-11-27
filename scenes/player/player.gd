extends CharacterBody2D

@export var speed := 300.0
@export var jump_velocity := -450.0
@export var color := Color.WHITE

var active := false
var frozen := false
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	$ColorRect.color = color

func set_active(value: bool) -> void:
	active = value

func _physics_process(delta: float) -> void:
	if frozen or not active:
		return
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	velocity.x = Input.get_axis("move_left", "move_right") * speed
	move_and_slide()
