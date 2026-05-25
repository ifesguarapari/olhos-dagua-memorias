extends Control

signal main_menu_requested
signal previous_memory_requested

const ITEMS_PATH := "res://data/items.json"

var items: Dictionary = {}
var main_menu_button: Button
var previous_memory_button: Button
var chapter_label: Label
var objective_label: Label
var tone_label: Label
var hunger_bar: ProgressBar
var stamina_bar: ProgressBar
var memory_label: Label
var inventory_label: Label
var status_label: Label
var status_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	items = JsonData.load_dict(ITEMS_PATH)
	_build()
	GameState.state_changed.connect(update_hud)
	GameState.inventory_changed.connect(update_hud)
	GameState.memory_unlocked.connect(func(_id: String) -> void: update_hud())
	QuestManager.quest_updated.connect(func(_id: String) -> void: update_hud())
	update_hud()


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _build() -> void:
	var panel := PanelContainer.new()
	panel.name = "HUDPanel"
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(350, 206)
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	vbox.add_child(actions)

	main_menu_button = _action_button("Menu")
	main_menu_button.tooltip_text = "Voltar ao menu principal"
	main_menu_button.pressed.connect(func() -> void: main_menu_requested.emit())
	actions.add_child(main_menu_button)

	previous_memory_button = _action_button("Memória anterior")
	previous_memory_button.tooltip_text = "Rever o fragmento de memória anterior"
	previous_memory_button.pressed.connect(func() -> void: previous_memory_requested.emit())
	actions.add_child(previous_memory_button)

	chapter_label = _label(15, Color("#D7ECFF"))
	vbox.add_child(chapter_label)

	objective_label = _label(13, Color("#F4FAFF"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(objective_label)

	tone_label = _label(12, Color("#BFD7F2"))
	vbox.add_child(tone_label)

	hunger_bar = _bar(Color("#C86D55"))
	vbox.add_child(hunger_bar)

	stamina_bar = _bar(Color("#6CA286"))
	vbox.add_child(stamina_bar)

	memory_label = _label(12, Color("#D7ECFF"))
	vbox.add_child(memory_label)

	inventory_label = _label(12, Color("#F4FAFF"))
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(inventory_label)

	status_label = _label(13, Color("#D7ECFF"))
	status_label.position = Vector2(20, 238)
	status_label.modulate.a = 0.0
	add_child(status_label)


func update_hud() -> void:
	if chapter_label == null:
		return
	chapter_label.text = _chapter_title(GameState.current_chapter)
	objective_label.text = QuestManager.get_primary_objective()
	tone_label.text = "Tom: %s  Chuva: %d%%" % [_tone_text(str(GameState.emotional_state.get("tone", "seeking"))), int(GameState.rain_level * 100.0)]
	hunger_bar.value = GameState.hunger
	hunger_bar.tooltip_text = "Fome"
	stamina_bar.value = GameState.stamina
	stamina_bar.tooltip_text = "Fôlego"
	memory_label.text = "Fragmentos de memória: %d" % GameState.memory_fragments.size()
	inventory_label.text = "Inventário: %s" % _inventory_text()
	if previous_memory_button != null:
		previous_memory_button.disabled = GameState.memory_fragments.is_empty()


func flash_status(message: String) -> void:
	status_label.text = message
	if status_tween != null and status_tween.is_running():
		status_tween.kill()
	status_label.modulate.a = 0.0
	status_tween = create_tween()
	status_tween.tween_property(status_label, "modulate:a", 1.0, 0.15)
	status_tween.tween_interval(1.35)
	status_tween.tween_property(status_label, "modulate:a", 0.0, 0.35)


func _inventory_text() -> String:
	if GameState.inventory.is_empty():
		return "mãos vazias"
	var names := PackedStringArray()
	for item_id in GameState.inventory:
		var item: Dictionary = items.get(str(item_id), {})
		names.append(str(item.get("name", str(item_id).replace("_", " "))))
	var text := ""
	for i in range(names.size()):
		if i > 0:
			text += ", "
		text += names[i]
	return text


func _chapter_title(chapter_id: String) -> String:
	match chapter_id:
		"chapter_01":
			return "Chuva na Casa Frágil"
		"chapter_02":
			return "Bichos de Nuvem"
		"chapter_03":
			return "A Panela Vazia Canta"
		"chapter_04":
			return "Estação das Partidas"
		"chapter_05":
			return "Rio de Lágrimas Douradas"
		"chapter_06":
			return "Filha na Janela"
		_:
			return "Memória"


func _tone_text(tone: String) -> String:
	match tone:
		"seeking":
			return "à procura"
		"hungry":
			return "com fome"
		"tender":
			return "terno"
		"guarded":
			return "guardado"
		"protective":
			return "protetor"
		"wonder":
			return "encantado"
		"playful":
			return "brincante"
		"curious":
			return "curioso"
		"community":
			return "comunitário"
		"ashamed":
			return "envergonhado"
		"listening":
			return "à escuta"
		"tired":
			return "cansado"
		"river":
			return "rio"
		"ancestral":
			return "ancestral"
		"witness":
			return "testemunha"
		"resolved":
			return "sereno"
		_:
			return "memória"


func _label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.01, 0.04, 0.08, 0.70))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


func _bar(fill: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.02, 0.08, 0.14, 0.55)
	bg.set_corner_radius_all(5)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	return bar


func _action_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(148, 30)
	button.add_theme_font_size_override("font_size", 12)
	_apply_button_font_colors(button)
	button.add_theme_stylebox_override("normal", _button_style(Color("#BFD7F2")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#D8E9FB")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#8EB7DD")))
	button.add_theme_stylebox_override("disabled", _button_style(Color("#8AA0B8")))
	return button


func _apply_button_font_colors(button: Button) -> void:
	var text_color := Color("#102235")
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_hover_pressed_color", text_color)
	button.add_theme_color_override("font_focus_color", text_color)
	button.add_theme_color_override("font_disabled_color", Color("#4B617A"))


func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#355F8A")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.13, 0.22, 0.76)
	style.border_color = Color("#6FA8DC")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0, 0, 0, 0.22)
	style.shadow_size = 10
	return style
