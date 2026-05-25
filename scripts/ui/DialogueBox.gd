extends Control

var panel: PanelContainer
var speaker_label: Label
var body_label: Label
var choices_box: VBoxContainer
var continue_button: Button
var current_has_choices := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	visible = false
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.line_changed.connect(_on_line_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or current_has_choices:
		return
	if event.is_action_pressed("interact"):
		DialogueManager.advance()
		get_viewport().set_input_as_handled()


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _build() -> void:
	panel = PanelContainer.new()
	panel.name = "DialoguePanel"
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 48
	panel.offset_right = -48
	panel.offset_top = -226
	panel.offset_bottom = -32
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.13, 0.22, 0.90), Color("#7FB5E6")))
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 18)
	speaker_label.add_theme_color_override("font_color", Color("#BFD7F2"))
	vbox.add_child(speaker_label)

	body_label = Label.new()
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 20)
	body_label.add_theme_color_override("font_color", Color("#F4FAFF"))
	body_label.custom_minimum_size = Vector2(0, 62)
	vbox.add_child(body_label)

	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 6)
	vbox.add_child(choices_box)

	continue_button = _make_button("Continuar")
	continue_button.pressed.connect(func() -> void: DialogueManager.advance())
	vbox.add_child(continue_button)


func _on_dialogue_started(_dialogue_id: String) -> void:
	visible = true


func _on_line_changed(line_data: Dictionary) -> void:
	visible = true
	speaker_label.text = str(line_data.get("speaker", ""))
	body_label.text = str(line_data.get("body", ""))

	for child in choices_box.get_children():
		child.queue_free()

	var choices: Array = line_data.get("choices", [])
	current_has_choices = choices.size() > 0
	continue_button.visible = not current_has_choices

	for i in range(choices.size()):
		var choice: Dictionary = choices[i]
		var button := _make_button(str(choice.get("text", "...")))
		button.pressed.connect(_on_choice_pressed.bind(i))
		choices_box.add_child(button)


func _on_dialogue_ended(_dialogue_id: String) -> void:
	visible = false
	current_has_choices = false


func _on_choice_pressed(index: int) -> void:
	DialogueManager.choose(index)


func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(0, 34)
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


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.25)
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
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style
