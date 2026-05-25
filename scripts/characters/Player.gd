extends CharacterBody2D

signal interact_requested

const BASE_SPEED := 152.0
const ACTOR_Z_OFFSET := 800

var facing := Vector2.DOWN
var walk_time := 0.0


func _ready() -> void:
	name = "Conceição"
	z_index = ACTOR_Z_OFFSET
	_ensure_collision()
	_ensure_camera()


func _physics_process(delta: float) -> void:
	if DialogueManager.is_active:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if GameState.touch_vector.length() > 0.05:
		input_vector = GameState.touch_vector
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()

	if input_vector.length() > 0.02:
		facing = input_vector.normalized()
		walk_time += delta * 8.0
		var hunger_penalty: float = clamp(1.0 - GameState.hunger * 0.004, 0.62, 1.0)
		var stamina_penalty: float = lerp(0.72, 1.0, GameState.stamina / 100.0)
		velocity = input_vector * BASE_SPEED * hunger_penalty * stamina_penalty
		GameState.spend_stamina(delta * 0.8)
	else:
		velocity = Vector2.ZERO
		GameState.adjust_stamina(delta * 3.0)

	move_and_slide()
	z_index = int(global_position.y) + ACTOR_Z_OFFSET
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not DialogueManager.is_active:
		interact_requested.emit()


func _draw() -> void:
	var bob := sin(walk_time) * 2.0 if velocity.length() > 1.0 else 0.0
	var shadow_color := Color(0.08, 0.08, 0.08, 0.22)
	_draw_soft_ellipse(Vector2(-18, 20), Vector2(36, 12), shadow_color)

	var dress := Color("#476A67")
	var skin := Color("#6F3F2B")
	var hair := Color("#211411")
	var scarf := Color("#E7B46A")

	var body := PackedVector2Array([
		Vector2(-15, 16 + bob),
		Vector2(-7, -10 + bob),
		Vector2(8, -10 + bob),
		Vector2(16, 16 + bob),
		Vector2(8, 22 + bob),
		Vector2(-8, 22 + bob)
	])
	draw_colored_polygon(body, dress)
	var outline := body.duplicate()
	outline.append(body[0])
	draw_polyline(outline, Color(0.08, 0.12, 0.12, 0.35), 1.5, true)

	draw_circle(Vector2(0, -24 + bob), 14, skin)
	draw_circle(Vector2(0, -29 + bob), 15, hair)
	draw_arc(Vector2(0, -27 + bob), 15, 0.1, 3.1, 18, hair, 6.0, true)
	draw_line(Vector2(-8, -13 + bob), Vector2(9, -12 + bob), scarf, 4.0, true)

	var eye_offset := facing.x * 2.0
	draw_circle(Vector2(-4 + eye_offset, -25 + bob), 1.4, Color("#1D1412"))
	draw_circle(Vector2(5 + eye_offset, -25 + bob), 1.4, Color("#1D1412"))


func _draw_soft_ellipse(top_left: Vector2, ellipse_size: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(top_left + ellipse_size * 0.5 + Vector2(cos(angle) * ellipse_size.x * 0.5, sin(angle) * ellipse_size.y * 0.5))
	draw_colored_polygon(points, color)


func _ensure_collision() -> void:
	if has_node("CollisionShape2D"):
		return
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 14
	shape.shape = circle
	shape.position = Vector2(0, 8)
	add_child(shape)


func _ensure_camera() -> void:
	if has_node("Camera2D"):
		return
	var camera := Camera2D.new()
	camera.name = "Camera2D"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.zoom = Vector2(1.15, 1.15)
	camera.enabled = true
	add_child(camera)
