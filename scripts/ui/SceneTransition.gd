extends Control

var label: Label
var panel: ColorRect
var active_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	modulate.a = 0.0
	panel = ColorRect.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.color = Color(0.02, 0.07, 0.12, 0.95)
	add_child(panel)

	label = Label.new()
	label.set_anchors_preset(Control.PRESET_CENTER)
	label.offset_left = -300
	label.offset_right = 300
	label.offset_top = -34
	label.offset_bottom = 34
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("#D7ECFF"))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	add_child(label)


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
