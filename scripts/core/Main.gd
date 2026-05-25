extends Node

const CHAPTERS_PATH := "res://data/chapters.json"
const PALETTES_PATH := "res://assets/palettes/emotional_palettes.json"
const MEMORY_CHAPTER_SCENE := preload("res://scenes/world/MemoryChapter.tscn")
const MAIN_MENU_SCENE := preload("res://scenes/ui/MainMenu.tscn")
const HUD_SCENE := preload("res://scenes/ui/HUD.tscn")
const DIALOGUE_BOX_SCENE := preload("res://scenes/ui/DialogueBox.tscn")
const TOUCH_JOYSTICK_SCENE := preload("res://scenes/ui/TouchJoystick.tscn")
const INTERACT_BUTTON_SCENE := preload("res://scenes/ui/InteractButton.tscn")
const PAUSE_MENU_SCENE := preload("res://scenes/ui/PauseMenu.tscn")
const RAIN_OVERLAY_SCENE := preload("res://scenes/ui/RainOverlay.tscn")
const SCENE_TRANSITION_SCENE := preload("res://scenes/ui/SceneTransition.tscn")
const PARALLAX_BACKDROP_SCENE := preload("res://scenes/world/ParallaxBackdrop.tscn")

var chapter_catalog: Dictionary = {}
var palettes: Dictionary = {}
var world_root: Node2D
var current_map
var player
var ui_layer: CanvasLayer
var main_menu
var hud
var dialogue_box
var touch_joystick
var interact_button
var pause_menu
var rain_overlay
var scene_transition
var parallax_backdrop
var game_started := false
var memory_review_cursor := -1
var memory_review_total := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_input_actions()
	chapter_catalog = JsonData.load_dict(CHAPTERS_PATH)
	palettes = JsonData.load_dict(PALETTES_PATH)
	GameState.chapter_changed.connect(_on_chapter_changed)
	GameState.game_reset.connect(_on_game_reset)
	_create_runtime_layers()
	_show_main_menu()


func _unhandled_input(event: InputEvent) -> void:
	if not game_started:
		return
	if event.is_action_pressed("pause_game"):
		_toggle_pause()


func _process(_delta: float) -> void:
	if not game_started or interact_button == null:
		return
	interact_button.set_available(_has_nearby_interaction())


func _create_runtime_layers() -> void:
	parallax_backdrop = PARALLAX_BACKDROP_SCENE.instantiate()
	add_child(parallax_backdrop)

	ui_layer = CanvasLayer.new()
	ui_layer.name = "UILayer"
	ui_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui_layer)

	rain_overlay = RAIN_OVERLAY_SCENE.instantiate()
	ui_layer.add_child(rain_overlay)

	hud = HUD_SCENE.instantiate()
	ui_layer.add_child(hud)
	hud.visible = false
	hud.main_menu_requested.connect(_return_to_main_menu)
	hud.previous_memory_requested.connect(_show_previous_memory_fragment)

	touch_joystick = TOUCH_JOYSTICK_SCENE.instantiate()
	ui_layer.add_child(touch_joystick)
	touch_joystick.visible = false

	interact_button = INTERACT_BUTTON_SCENE.instantiate()
	ui_layer.add_child(interact_button)
	interact_button.visible = false
	interact_button.interact_requested.connect(_on_player_interact_requested)

	dialogue_box = DIALOGUE_BOX_SCENE.instantiate()
	ui_layer.add_child(dialogue_box)

	pause_menu = PAUSE_MENU_SCENE.instantiate()
	ui_layer.add_child(pause_menu)
	pause_menu.visible = false
	pause_menu.resume_requested.connect(_resume_game)
	pause_menu.save_requested.connect(_save_game)
	pause_menu.load_requested.connect(_load_game_from_pause)
	pause_menu.reset_requested.connect(_reset_game_from_pause)
	pause_menu.main_menu_requested.connect(_return_to_main_menu)

	scene_transition = SCENE_TRANSITION_SCENE.instantiate()
	ui_layer.add_child(scene_transition)


func _show_main_menu() -> void:
	game_started = false
	_clear_world()
	_set_runtime_ui_visible(false)
	if DialogueManager.is_active:
		DialogueManager.end()
	if dialogue_box != null:
		dialogue_box.visible = false
	get_tree().paused = false

	if main_menu != null:
		main_menu.queue_free()
	main_menu = MAIN_MENU_SCENE.instantiate()
	ui_layer.add_child(main_menu)
	main_menu.start_requested.connect(_start_game)
	main_menu.load_requested.connect(_load_game_from_menu)
	main_menu.save_requested.connect(_save_game)
	main_menu.reset_requested.connect(_reset_game_from_menu)


func _start_game() -> void:
	game_started = true
	memory_review_cursor = -1
	memory_review_total = GameState.memory_fragments.size()
	if main_menu != null:
		main_menu.queue_free()
		main_menu = null
	_set_runtime_ui_visible(true)
	QuestManager.start_quest("mother_eyes")
	_load_current_chapter()
	if not bool(GameState.flags.get("intro_seen", false)):
		GameState.set_flag("intro_seen", true)
		DialogueManager.start("intro_arrival")


func _set_runtime_ui_visible(value: bool) -> void:
	if hud != null:
		hud.visible = value
	if touch_joystick != null:
		touch_joystick.visible = value
	if interact_button != null:
		interact_button.set_available(false)
	if rain_overlay != null:
		rain_overlay.visible = value
	if pause_menu != null:
		pause_menu.visible = false


func _load_current_chapter() -> void:
	_clear_world()
	var chapter: Dictionary = _get_chapter(GameState.current_chapter)
	_start_chapter_quest(str(chapter.get("id", GameState.current_chapter)))
	var palette: Dictionary = _get_palette(str(chapter.get("palette", "rain_warmth")))
	parallax_backdrop.set_palette(palette)
	rain_overlay.set_palette(palette)

	world_root = Node2D.new()
	world_root.name = "World"
	add_child(world_root)
	move_child(world_root, 1)

	current_map = MEMORY_CHAPTER_SCENE.instantiate()
	current_map.player_spawned.connect(_on_player_spawned)
	world_root.add_child(current_map)
	current_map.load_map("res://data/maps/%s" % str(chapter.get("map_file", "chapter_01_fragile_house.json")))


func _clear_world() -> void:
	player = null
	current_map = null
	if world_root != null:
		world_root.queue_free()
		world_root = null


func _on_player_spawned(spawned_player) -> void:
	player = spawned_player
	var callback: Callable = Callable(self, "_on_player_interact_requested")
	if not player.interact_requested.is_connected(callback):
		player.interact_requested.connect(callback)


func _on_player_interact_requested() -> void:
	if current_map == null or DialogueManager.is_active:
		return
	current_map.interact_nearest(player.global_position)


func _has_nearby_interaction() -> bool:
	if current_map == null or player == null or DialogueManager.is_active:
		return false
	if not current_map.has_method("has_interaction_near"):
		return false
	return current_map.has_interaction_near(player.global_position)


func _on_chapter_changed(_chapter_id: String) -> void:
	if not game_started:
		return
	var chapter: Dictionary = _get_chapter(GameState.current_chapter)
	var title: String = str(chapter.get("title", "Memória"))
	scene_transition.play_transition(title, Callable(self, "_load_current_chapter"))


func _toggle_pause() -> void:
	if pause_menu.visible:
		_resume_game()
	else:
		_pause_game()


func _pause_game() -> void:
	get_tree().paused = true
	pause_menu.show_menu()


func _resume_game() -> void:
	get_tree().paused = false
	pause_menu.visible = false


func _save_game() -> void:
	var saved: bool = GameState.save_game()
	if hud != null:
		hud.flash_status("Salvo" if saved else "Falha ao salvar")
	if main_menu != null:
		main_menu.set_status("Salvo" if saved else "Falha ao salvar")


func _load_game_from_menu() -> void:
	if GameState.load_game():
		_start_game()
	else:
		main_menu.set_status("Nenhum salvamento encontrado")


func _load_game_from_pause() -> void:
	game_started = false
	if GameState.load_game():
		game_started = true
		_resume_game()
		_load_current_chapter()
		hud.flash_status("Carregado")
	else:
		game_started = true
		hud.flash_status("Nenhum salvamento encontrado")


func _reset_game_from_menu() -> void:
	GameState.reset_game()
	QuestManager.start_quest("mother_eyes")
	if main_menu != null:
		main_menu.set_status("Estado do jogo reiniciado")


func _reset_game_from_pause() -> void:
	GameState.reset_game()
	QuestManager.start_quest("mother_eyes")
	_resume_game()
	_load_current_chapter()
	DialogueManager.start("intro_arrival")


func _return_to_main_menu() -> void:
	_resume_game()
	_show_main_menu()


func _show_previous_memory_fragment() -> void:
	if DialogueManager.is_active:
		if hud != null:
			hud.flash_status("Termine o diálogo atual primeiro")
		return

	var fragment_count: int = GameState.memory_fragments.size()
	if fragment_count == 0:
		if hud != null:
			hud.flash_status("Nenhum fragmento de memória ainda")
		return

	if memory_review_total != fragment_count or memory_review_cursor < 0 or memory_review_cursor > fragment_count:
		memory_review_cursor = fragment_count
		memory_review_total = fragment_count

	memory_review_cursor -= 1
	if memory_review_cursor < 0:
		memory_review_cursor = fragment_count - 1

	var fragment_id: String = str(GameState.memory_fragments[memory_review_cursor])
	var fragment_data: Dictionary = _find_memory_fragment_data(fragment_id)
	var title: String = _memory_fragment_title(fragment_id, fragment_data)
	var dialogue_id: String = str(fragment_data.get("dialogue_id", ""))
	var started: bool = false
	if dialogue_id != "":
		started = DialogueManager.start(dialogue_id)
	if not started:
		DialogueManager.start_single_line(
			"memory_review_%s" % fragment_id,
			"Fragmento de memória",
			"Conceição fecha os olhos. A lembrança volta pelo nome que ficou: %s." % title
		)
	if hud != null:
		hud.flash_status("Relembrando: %s" % title)


func _on_game_reset() -> void:
	GameState.set_touch_vector(Vector2.ZERO)
	memory_review_cursor = -1
	memory_review_total = 0


func _get_chapter(chapter_id: String) -> Dictionary:
	var chapters: Array = chapter_catalog.get("chapters", [])
	for chapter in chapters:
		if typeof(chapter) == TYPE_DICTIONARY and str(chapter.get("id", "")) == chapter_id:
			return chapter
	return {
		"id": "chapter_01",
		"title": "Chuva na Casa Frágil",
		"map_file": "chapter_01_fragile_house.json",
		"palette": "rain_warmth"
	}


func _get_palette(palette_id: String) -> Dictionary:
	if palettes.has(palette_id):
		return palettes[palette_id]
	return palettes.get("rain_warmth", {})


func _find_memory_fragment_data(fragment_id: String) -> Dictionary:
	var chapters_value: Variant = chapter_catalog.get("chapters", [])
	if typeof(chapters_value) != TYPE_ARRAY:
		return {}
	var chapters: Array = chapters_value
	for chapter_value in chapters:
		if typeof(chapter_value) != TYPE_DICTIONARY:
			continue
		var chapter: Dictionary = chapter_value
		var map_file: String = str(chapter.get("map_file", ""))
		if map_file == "":
			continue
		var map_data: Dictionary = JsonData.load_dict("res://data/maps/%s" % map_file)
		var objects_value: Variant = map_data.get("objects", [])
		if typeof(objects_value) != TYPE_ARRAY:
			continue
		var objects: Array = objects_value
		for object_value in objects:
			if typeof(object_value) != TYPE_DICTIONARY:
				continue
			var object_data: Dictionary = object_value
			var effects: Dictionary = {}
			var effects_value: Variant = object_data.get("effects", {})
			if typeof(effects_value) == TYPE_DICTIONARY:
				effects = effects_value
			var object_id: String = str(object_data.get("id", ""))
			var memory_id: String = str(effects.get("memory", object_id))
			if object_id == fragment_id or memory_id == fragment_id:
				var result: Dictionary = object_data.duplicate(true)
				result["chapter_id"] = str(chapter.get("id", ""))
				result["chapter_title"] = str(chapter.get("title", ""))
				return result
	return {}


func _memory_fragment_title(fragment_id: String, fragment_data: Dictionary) -> String:
	var title: String = str(fragment_data.get("title", ""))
	if title != "":
		return title
	return fragment_id.replace("_", " ").capitalize()


func _start_chapter_quest(chapter_id: String) -> void:
	match chapter_id:
		"chapter_01":
			QuestManager.start_quest("mother_eyes")
		"chapter_02":
			QuestManager.start_quest("cloud_animals")
		"chapter_03":
			QuestManager.start_quest("empty_pan_supper")
		"chapter_04":
			QuestManager.start_quest("station_departures")
		"chapter_05":
			QuestManager.start_quest("river_blessing")
		"chapter_06":
			QuestManager.start_quest("daughter_question")


func _ensure_input_actions() -> void:
	_bind_key("move_left", KEY_A)
	_bind_key("move_left", KEY_LEFT)
	_bind_key("move_right", KEY_D)
	_bind_key("move_right", KEY_RIGHT)
	_bind_key("move_up", KEY_W)
	_bind_key("move_up", KEY_UP)
	_bind_key("move_down", KEY_S)
	_bind_key("move_down", KEY_DOWN)
	_bind_key("interact", KEY_SPACE)
	_bind_key("interact", KEY_ENTER)
	_bind_key("pause_game", KEY_ESCAPE)


func _bind_key(action: String, keycode: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == keycode:
			return
	var key := InputEventKey.new()
	key.physical_keycode = keycode
	InputMap.action_add_event(action, key)
