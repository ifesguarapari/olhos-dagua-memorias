extends Area2D

enum SisterState {
	IDLE,
	TURNING,
	WALKING
}

enum SisterOrientation {
	BACK_LEFT,
	BACK_RIGHT,
	FRONT_RIGHT,
	FRONT_LEFT
}

const ACTOR_Z_OFFSET := 800
const SISTER_IDS := ["sister_ana", "sister_bia"]
const SISTER_IDLE_DURATION := 5.0
const SISTER_WALK_DURATION := 3.0
const SISTER_WALK_SPEED := 30.0
const SISTER_INTERACTION_DISTANCE := 86.0
const SISTER_ROAM_RADIUS := Vector2(150.0, 84.0)
const SISTER_SPRITE_FEET_Y := 19.0
const SISTER_IDLE_SCALE := 0.18
const SISTER_WALK_BACK_SCALE := 0.17
const SISTER_WALK_FRONT_SCALE := 0.17
const SISTER_TURN_STEP_DURATION := 0.5
const SISTER_WALK_DIRECTIONS := [
	Vector2(-0.894427, -0.447214),
	Vector2(0.894427, -0.447214),
	Vector2(-0.894427, 0.447214),
	Vector2(0.894427, 0.447214)
]

var character_id := ""
var dialogue_id := ""
var display_name := ""
var palette: Array = []
var sister_enabled := false
var sister_state := SisterState.IDLE
var sister_origin := Vector2.ZERO
var sister_direction := Vector2.DOWN
var sister_state_time_left := 0.0
var sister_expression_time_left := 0.0
var sister_smiling := false
var sister_orientation := SisterOrientation.FRONT_RIGHT
var sister_target_orientation := SisterOrientation.FRONT_RIGHT
var sister_turn_time_left := 0.0
var sister_state_after_turn := SisterState.IDLE
var sister_waiting_for_player := false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animated_sprite.visible = sister_enabled
	_update_label()
	if sister_enabled:
		animated_sprite.animation_finished.connect(_on_sister_animation_finished)
		sister_origin = position
		_start_sister_idle()
		_play_sister_animation()
	queue_redraw()


func _process(delta: float) -> void:
	if not sister_enabled:
		return

	if _update_sister_interaction_pause():
		_play_sister_animation()
		return

	if DialogueManager.is_active:
		if sister_state != SisterState.IDLE:
			_begin_sister_idle()
		_play_sister_animation()
		return

	if sister_state == SisterState.WALKING:
		sister_state_time_left -= delta
		_move_sister(sister_direction, delta)
		if sister_state_time_left <= 0.0:
			_start_sister_idle()
	elif sister_state == SisterState.TURNING:
		_move_sister(_get_sister_orientation_direction(), delta)
		sister_turn_time_left -= delta
		if sister_turn_time_left <= 0.0:
			if sister_orientation == sister_target_orientation:
				_finish_sister_turn()
			else:
				_step_sister_orientation()
				sister_turn_time_left = SISTER_TURN_STEP_DURATION
	else:
		sister_state_time_left -= delta
		_update_sister_expression(delta)
		if sister_state_time_left <= 0.0 and not sister_smiling:
			_start_sister_walk()

	_play_sister_animation()


func configure(data: Dictionary, character_data: Dictionary) -> void:
	character_id = str(data.get("character_id", ""))
	dialogue_id = str(data.get("dialogue_id", ""))
	display_name = str(data.get("label", character_data.get("name", character_id)))
	palette = character_data.get("palette", ["#241A17", "#70432F", "#D4A15F", "#4D5D75"])
	sister_enabled = SISTER_IDS.has(character_id)
	if sister_enabled:
		display_name = "Irmã"
	_update_label()
	queue_redraw()


func interact() -> void:
	if dialogue_id != "":
		DialogueManager.start(dialogue_id)


func _draw() -> void:
	_draw_ellipse(Vector2(-17, 17), Vector2(34, 11), Color(0.06, 0.06, 0.06, 0.22))
	if sister_enabled:
		return

	var hair := Color.from_string(str(palette[0] if palette.size() > 0 else "#241A17"), Color("#241A17"))
	var skin := Color.from_string(str(palette[1] if palette.size() > 1 else "#70432F"), Color("#70432F"))
	var cloth := Color.from_string(str(palette[3] if palette.size() > 3 else "#4D5D75"), Color("#4D5D75"))
	var accent := Color.from_string(str(palette[2] if palette.size() > 2 else "#D4A15F"), Color("#D4A15F"))

	var body := PackedVector2Array([
		Vector2(-13, 14),
		Vector2(-7, -8),
		Vector2(7, -8),
		Vector2(14, 14),
		Vector2(7, 20),
		Vector2(-7, 20)
	])
	draw_colored_polygon(body, cloth)
	var outline := body.duplicate()
	outline.append(body[0])
	draw_polyline(outline, Color(0.1, 0.1, 0.1, 0.28), 1.0, true)

	draw_circle(Vector2(0, -22), 13, skin)
	draw_circle(Vector2(0, -27), 14, hair)
	draw_arc(Vector2(0, -24), 14, 0.15, 3.0, 18, hair, 6.0, true)
	draw_line(Vector2(-8, -9), Vector2(8, -9), accent, 3.0, true)


func _update_label() -> void:
	var label := get_node_or_null("NameLabel") as Label
	if label != null:
		label.text = display_name
		if sister_enabled:
			label.position = Vector2(-52, -112)
			label.size = Vector2(104, 24)
		else:
			label.position = Vector2(-42, -62)
			label.size = Vector2(84, 24)


func _start_sister_idle() -> void:
	sister_smiling = false
	var player_direction := _get_sister_direction_to_player()
	if not player_direction.is_zero_approx():
		_start_sister_turn(player_direction, SisterState.IDLE)
		return
	_begin_sister_idle()


func _begin_sister_idle() -> void:
	sister_state = SisterState.IDLE
	sister_state_time_left = SISTER_IDLE_DURATION
	sister_expression_time_left = randf_range(0.8, 1.8)
	sister_smiling = false


func _start_sister_walk() -> void:
	sister_smiling = false

	var valid_directions: Array[Vector2] = []
	for direction in SISTER_WALK_DIRECTIONS:
		var projected_offset: Vector2 = position + direction * SISTER_WALK_SPEED * SISTER_WALK_DURATION - sister_origin
		if abs(projected_offset.x) <= SISTER_ROAM_RADIUS.x and abs(projected_offset.y) <= SISTER_ROAM_RADIUS.y:
			valid_directions.append(direction)

	if valid_directions.is_empty():
		sister_direction = (sister_origin - position).normalized()
		if sister_direction.is_zero_approx():
			sister_direction = Vector2.DOWN
	else:
		sister_direction = valid_directions.pick_random()
	_start_sister_turn(sister_direction, SisterState.WALKING)


func _begin_sister_walk() -> void:
	sister_state = SisterState.WALKING
	sister_state_time_left = SISTER_WALK_DURATION


func _update_sister_expression(delta: float) -> void:
	if sister_smiling:
		return

	sister_expression_time_left -= delta
	if sister_expression_time_left > 0.0:
		return

	if _is_sister_facing_front() and randf() < 0.45:
		sister_smiling = true
		_play_sister_animation()
	else:
		sister_expression_time_left = randf_range(0.8, 1.8)


func _get_sister_direction_to_player() -> Vector2:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return Vector2.ZERO
	var player_offset := player.global_position - global_position
	if player_offset.length() > 1.0:
		return player_offset.normalized()
	return Vector2.ZERO


func _update_sister_interaction_pause() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var player_is_near := player != null and global_position.distance_to(player.global_position) <= SISTER_INTERACTION_DISTANCE
	if player_is_near:
		if not sister_waiting_for_player:
			sister_waiting_for_player = true
			_begin_sister_idle()
		return true

	if sister_waiting_for_player:
		sister_waiting_for_player = false
		_begin_sister_idle()
	return false


func _start_sister_turn(direction: Vector2, state_after_turn: int) -> void:
	_set_sister_target_orientation(direction)
	if sister_orientation == sister_target_orientation:
		if state_after_turn == SisterState.WALKING:
			_begin_sister_walk()
		else:
			_begin_sister_idle()
		return

	sister_state = SisterState.TURNING
	sister_state_after_turn = state_after_turn
	sister_turn_time_left = SISTER_TURN_STEP_DURATION


func _set_sister_target_orientation(direction: Vector2) -> void:
	if direction.y < -0.01:
		sister_target_orientation = SisterOrientation.BACK_RIGHT if direction.x > 0.01 else SisterOrientation.BACK_LEFT
	else:
		sister_target_orientation = SisterOrientation.FRONT_LEFT if direction.x < -0.01 else SisterOrientation.FRONT_RIGHT


func _step_sister_orientation() -> void:
	var clockwise_steps: int = (sister_target_orientation - sister_orientation + 4) % 4
	var counter_clockwise_steps: int = (sister_orientation - sister_target_orientation + 4) % 4
	if clockwise_steps <= counter_clockwise_steps:
		sister_orientation = (sister_orientation + 1) % 4
	else:
		sister_orientation = (sister_orientation + 3) % 4


func _finish_sister_turn() -> void:
	if sister_state_after_turn == SisterState.WALKING:
		_begin_sister_walk()
	else:
		_begin_sister_idle()


func _get_sister_orientation_direction() -> Vector2:
	match sister_orientation:
		SisterOrientation.BACK_LEFT:
			return SISTER_WALK_DIRECTIONS[0]
		SisterOrientation.BACK_RIGHT:
			return SISTER_WALK_DIRECTIONS[1]
		SisterOrientation.FRONT_LEFT:
			return SISTER_WALK_DIRECTIONS[2]
		_:
			return SISTER_WALK_DIRECTIONS[3]


func _move_sister(direction: Vector2, delta: float) -> void:
	position += direction * SISTER_WALK_SPEED * delta
	var offset := position - sister_origin
	offset.x = clamp(offset.x, -SISTER_ROAM_RADIUS.x, SISTER_ROAM_RADIUS.x)
	offset.y = clamp(offset.y, -SISTER_ROAM_RADIUS.y, SISTER_ROAM_RADIUS.y)
	position = sister_origin + offset
	z_index = int(global_position.y) + ACTOR_Z_OFFSET


func _is_sister_facing_front() -> bool:
	return sister_orientation == SisterOrientation.FRONT_RIGHT or sister_orientation == SisterOrientation.FRONT_LEFT


func _on_sister_animation_finished() -> void:
	if not sister_enabled or animated_sprite.animation != &"smiling-front-right":
		return
	sister_smiling = false
	sister_expression_time_left = randf_range(0.8, 1.8)
	_play_sister_animation()


func _play_sister_animation() -> void:
	var direction_name := "front-right"
	if sister_orientation == SisterOrientation.BACK_LEFT or sister_orientation == SisterOrientation.BACK_RIGHT:
		direction_name = "back-left"
	animated_sprite.flip_h = sister_orientation == SisterOrientation.BACK_RIGHT or sister_orientation == SisterOrientation.FRONT_LEFT

	var animation_name := StringName("idle-%s" % direction_name)
	if sister_state == SisterState.WALKING or sister_state == SisterState.TURNING:
		animation_name = StringName("walking-%s" % direction_name)
	elif sister_smiling and direction_name == "front-right":
		animation_name = &"smiling-front-right"

	_align_sister_sprite(animation_name)
	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)


func _align_sister_sprite(animation_name: StringName) -> void:
	var frame_texture := animated_sprite.sprite_frames.get_frame_texture(animation_name, 0)
	if frame_texture != null:
		var sprite_scale := SISTER_IDLE_SCALE
		if String(animation_name).begins_with("walking-back-"):
			sprite_scale = SISTER_WALK_BACK_SCALE
		elif String(animation_name).begins_with("walking-front-"):
			sprite_scale = SISTER_WALK_FRONT_SCALE
		animated_sprite.scale = Vector2(sprite_scale, sprite_scale)
		animated_sprite.position.y = SISTER_SPRITE_FEET_Y - frame_texture.get_height() * animated_sprite.scale.y * 0.5


func _draw_ellipse(top_left: Vector2, ellipse_size: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(top_left + ellipse_size * 0.5 + Vector2(cos(angle) * ellipse_size.x * 0.5, sin(angle) * ellipse_size.y * 0.5))
	draw_colored_polygon(points, color)
