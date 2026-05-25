extends Control

var radius := 62.0
var knob_radius := 22.0
var center := Vector2.ZERO
var knob := Vector2.ZERO
var dragging := false
var active_pointer := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	center = size * 0.5
	knob = center


func _fit_to_viewport() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(22, max(20.0, viewport_size.y - 172.0))
	size = Vector2(150, 150)
	center = size * 0.5
	if not dragging:
		knob = center
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _inside(event.position):
			dragging = true
			active_pointer = event.index
			_update_knob(event.position)
		elif active_pointer == event.index:
			_release()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and dragging and event.index == active_pointer:
		_update_knob(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and _inside(event.position):
			dragging = true
			active_pointer = -2
			_update_knob(event.position)
		elif event.button_index == MOUSE_BUTTON_LEFT and active_pointer == -2:
			_release()
	elif event is InputEventMouseMotion and dragging and active_pointer == -2:
		_update_knob(event.position)


func _draw() -> void:
	center = size * 0.5
	var base_color := Color(0.05, 0.13, 0.22, 0.48)
	var ring_color := Color("#8EB7DD")
	ring_color.a = 0.5
	draw_circle(center, radius, base_color)
	draw_arc(center, radius, 0, TAU, 64, ring_color, 2.0, true)
	draw_circle(knob, knob_radius, Color(0.75, 0.84, 0.95, 0.86))
	draw_circle(knob, knob_radius * 0.42, Color(0.07, 0.18, 0.30, 0.48))


func _update_knob(local_position: Vector2) -> void:
	var delta := local_position - center
	if delta.length() > radius:
		delta = delta.normalized() * radius
	knob = center + delta
	GameState.set_touch_vector(delta / radius)
	queue_redraw()


func _release() -> void:
	dragging = false
	active_pointer = -1
	knob = center
	GameState.set_touch_vector(Vector2.ZERO)
	queue_redraw()


func _inside(local_position: Vector2) -> bool:
	return local_position.distance_to(center) <= radius + 20.0
