extends Control

signal start_requested
signal load_requested
signal save_requested
signal reset_requested

var status_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	_build()


func set_status(message: String) -> void:
	status_label.text = message


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _build() -> void:
	var background := ColorRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color("#446F94")
	add_child(background)

	var wash := MenuWash.new()
	wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)

	var title := Label.new()
	title.text = "Olhos d'água: Memórias"
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.offset_top = 86
	title.offset_left = -360
	title.offset_right = 360
	title.offset_bottom = 160
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("#F4FAFF"))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.42))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Uma aventura de memórias iluminada pela chuva no interior de Minas Gerais"
	subtitle.set_anchors_preset(Control.PRESET_CENTER_TOP)
	subtitle.offset_top = 156
	subtitle.offset_left = -330
	subtitle.offset_right = 330
	subtitle.offset_bottom = 198
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#4B617A"))
	add_child(subtitle)

	var buttons := VBoxContainer.new()
	buttons.set_anchors_preset(Control.PRESET_CENTER)
	buttons.offset_left = -128
	buttons.offset_right = 128
	buttons.offset_top = -18
	buttons.offset_bottom = 176
	buttons.add_theme_constant_override("separation", 10)
	add_child(buttons)

	var begin := _button("Começar")
	begin.pressed.connect(func() -> void: start_requested.emit())
	buttons.add_child(begin)

	var load := _button("Carregar")
	load.pressed.connect(func() -> void: load_requested.emit())
	buttons.add_child(load)

	var save := _button("Salvar")
	save.pressed.connect(func() -> void: save_requested.emit())
	buttons.add_child(save)

	var reset := _button("Reiniciar")
	reset.pressed.connect(func() -> void: reset_requested.emit())
	buttons.add_child(reset)

	status_label = Label.new()
	status_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	status_label.offset_left = -240
	status_label.offset_right = 240
	status_label.offset_top = -96
	status_label.offset_bottom = -60
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color("#F4FAFF"))
	add_child(status_label)


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(256, 42)
	button.add_theme_font_size_override("font_size", 17)
	_apply_button_font_colors(button)
	button.add_theme_stylebox_override("normal", _style(Color("#BFD7F2")))
	button.add_theme_stylebox_override("hover", _style(Color("#D8E9FB")))
	button.add_theme_stylebox_override("pressed", _style(Color("#8EB7DD")))
	return button


func _apply_button_font_colors(button: Button) -> void:
	var text_color := Color("#102235")
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_hover_pressed_color", text_color)
	button.add_theme_color_override("font_focus_color", text_color)
	button.add_theme_color_override("font_disabled_color", Color("#4B617A"))


func _style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#355F8A")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	style.shadow_color = Color(0, 0, 0, 0.18)
	style.shadow_size = 4
	return style


class MenuWash:
	extends Control

	func _draw() -> void:
		var sky: Color = Color("#8FB6D9")
		var earth: Color = Color("#4F6F8A")
		draw_rect(Rect2(Vector2.ZERO, size), sky, true)
		var horizon_y: float = size.y * 0.62
		draw_rect(Rect2(Vector2(0, horizon_y), Vector2(size.x, size.y - horizon_y)), earth, true)
		for i in range(18):
			var x: float = fmod(float(i * 137), max(size.x, 1.0))
			var y: float = 110.0 + sin(float(i) * 1.7) * 44.0
			var color: Color = Color("#F4FAFF")
			color.a = 0.08
			draw_circle(Vector2(x, y), 46.0 + float(i % 4) * 18.0, color)
		var river: PackedVector2Array = PackedVector2Array([
			Vector2(size.x * 0.38, size.y),
			Vector2(size.x * 0.48, horizon_y),
			Vector2(size.x * 0.56, horizon_y),
			Vector2(size.x * 0.68, size.y)
		])
		draw_colored_polygon(river, Color(0.47, 0.66, 0.79, 0.42))
