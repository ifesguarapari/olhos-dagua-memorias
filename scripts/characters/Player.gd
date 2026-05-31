extends CharacterBody2D

signal interact_requested

const BASE_SPEED := 152.0
const ACTOR_Z_OFFSET := 800

var facing := Vector2.DOWN

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	name = "Conceição"
	z_index = ACTOR_Z_OFFSET
	_update_animation()


func _physics_process(delta: float) -> void:
	if DialogueManager.is_active:
		velocity = Vector2.ZERO
		move_and_slide()
		_update_animation()
		return

	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if GameState.touch_vector.length() > 0.05:
		input_vector = GameState.touch_vector
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()

	if input_vector.length() > 0.02:
		facing = input_vector.normalized()
		var hunger_penalty: float = clamp(1.0 - GameState.hunger * 0.004, 0.62, 1.0)
		var stamina_penalty: float = lerp(0.72, 1.0, GameState.stamina / 100.0)
		velocity = input_vector * BASE_SPEED * hunger_penalty * stamina_penalty
		GameState.spend_stamina(delta * 0.8)
	else:
		velocity = Vector2.ZERO
		GameState.adjust_stamina(delta * 3.0)

	move_and_slide()
	z_index = int(global_position.y) + ACTOR_Z_OFFSET
	_update_animation()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not DialogueManager.is_active:
		interact_requested.emit()


func _draw() -> void:
	var shadow_color := Color(0.08, 0.08, 0.08, 0.22)
	_draw_soft_ellipse(Vector2(-18, 20), Vector2(36, 12), shadow_color)


func _update_animation() -> void:
	var moving := velocity.length() > 1.0
	var direction_name := "front-right"
	if facing.y < -0.01:
		direction_name = "back-left"
		animated_sprite.flip_h = facing.x > 0.01
	else:
		animated_sprite.flip_h = facing.x < -0.01

	var movement_name := "running" if moving else "idle"
	var animation_name := StringName("%s-%s" % [movement_name, direction_name])
	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)


func _draw_soft_ellipse(top_left: Vector2, ellipse_size: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(top_left + ellipse_size * 0.5 + Vector2(cos(angle) * ellipse_size.x * 0.5, sin(angle) * ellipse_size.y * 0.5))
	draw_colored_polygon(points, color)
