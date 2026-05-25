extends Control

signal resume_requested
signal save_requested
signal load_requested
signal reset_requested
signal main_menu_requested


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func show_menu() -> void:
	_fit_to_viewport()
	visible = true


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _build() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.07, 0.12, 0.66)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -170
	panel.offset_right = 170
	panel.offset_top = -170
	panel.offset_bottom = 170
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "Pausado"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#D7ECFF"))
	vbox.add_child(title)

	var resume := _button("Continuar")
	resume.pressed.connect(func() -> void: resume_requested.emit())
	vbox.add_child(resume)

	var save := _button("Salvar")
	save.pressed.connect(func() -> void: save_requested.emit())
	vbox.add_child(save)

	var load := _button("Carregar")
	load.pressed.connect(func() -> void: load_requested.emit())
	vbox.add_child(load)

	var reset := _button("Reiniciar Estado")
	reset.pressed.connect(func() -> void: reset_requested.emit())
	vbox.add_child(reset)

	var main_menu := _button("Menu Inicial")
	main_menu.pressed.connect(func() -> void: main_menu_requested.emit())
	vbox.add_child(main_menu)


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(272, 40)
	button.add_theme_font_size_override("font_size", 16)
	_apply_button_font_colors(button)
	button.add_theme_stylebox_override("normal", _button_style(Color("#BFD7F2")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#D8E9FB")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#8EB7DD")))
	return button


func _apply_button_font_colors(button: Button) -> void:
	var text_color := Color("#102235")
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_hover_pressed_color", text_color)
	button.add_theme_color_override("font_focus_color", text_color)
	button.add_theme_color_override("font_disabled_color", Color("#4B617A"))


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.13, 0.22, 0.94)
	style.border_color = Color("#6FA8DC")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.28)
	style.shadow_size = 12
	return style


func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#355F8A")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style
