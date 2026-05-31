extends Control

var active_tween: Tween

@onready var label: Label = $Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	modulate.a = 0.0


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size


func play_transition(title: String, callback: Callable) -> void:
	if active_tween != null and active_tween.is_running():
		active_tween.kill()
	label.text = title
	visible = true
	modulate.a = 0.0
	active_tween = create_tween()
	active_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	active_tween.tween_property(self, "modulate:a", 1.0, 0.38)
	active_tween.tween_callback(callback)
	active_tween.tween_interval(0.38)
	active_tween.tween_property(self, "modulate:a", 0.0, 0.55)
	active_tween.tween_callback(func() -> void: visible = false)
