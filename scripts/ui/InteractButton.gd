extends Control

signal interact_requested

var button: Button
var available := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	_build()


func _process(_delta: float) -> void:
	if button != null:
		button.disabled = DialogueManager.is_active or not available
		var button_color: Color = button.modulate
		button_color.a = 0.48 if button.disabled else 1.0
		button.modulate = button_color
	visible = available


func _fit_to_viewport() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(max(20.0, viewport_size.x - 190.0), max(20.0, viewport_size.y - 104.0))
	size = Vector2(168, 72)


func _build() -> void:
	button = Button.new()
	button.text = "Interagir"
	button.custom_minimum_size = Vector2(168, 58)
	button.size = Vector2(168, 58)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	_apply_button_font_colors(button)
	button.add_theme_stylebox_override("normal", _button_style(Color("#BFD7F2")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#D8E9FB")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#8EB7DD")))
	button.add_theme_stylebox_override("disabled", _button_style(Color("#8AA0B8")))
	button.pressed.connect(_on_button_pressed)
	add_child(button)


func _on_button_pressed() -> void:
	if DialogueManager.is_active or not available:
		return
	interact_requested.emit()


func set_available(value: bool) -> void:
	available = value
	visible = available


func _apply_button_font_colors(target_button: Button) -> void:
	var text_color := Color("#102235")
	target_button.add_theme_color_override("font_color", text_color)
	target_button.add_theme_color_override("font_hover_color", text_color)
	target_button.add_theme_color_override("font_pressed_color", text_color)
	target_button.add_theme_color_override("font_hover_pressed_color", text_color)
	target_button.add_theme_color_override("font_focus_color", text_color)
	target_button.add_theme_color_override("font_disabled_color", Color("#4B617A"))


func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#355F8A")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.shadow_color = Color(0, 0, 0, 0.18)
	style.shadow_size = 5
	return style
