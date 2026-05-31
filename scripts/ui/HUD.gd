extends Control

signal main_menu_requested
signal previous_memory_requested

const ITEMS_PATH := "res://data/items.json"

var items: Dictionary = {}
var status_tween: Tween

@onready var main_menu_button: Button = $HUDPanel/Margin/VBox/Actions/MainMenuButton
@onready var previous_memory_button: Button = $HUDPanel/Margin/VBox/Actions/PreviousMemoryButton
@onready var chapter_label: Label = $HUDPanel/Margin/VBox/ChapterLabel
@onready var objective_label: Label = $HUDPanel/Margin/VBox/ObjectiveLabel
@onready var tone_label: Label = $HUDPanel/Margin/VBox/ToneLabel
@onready var hunger_bar: ProgressBar = $HUDPanel/Margin/VBox/HungerBar
@onready var stamina_bar: ProgressBar = $HUDPanel/Margin/VBox/StaminaBar
@onready var memory_label: Label = $HUDPanel/Margin/VBox/MemoryLabel
@onready var inventory_label: Label = $HUDPanel/Margin/VBox/InventoryLabel
@onready var status_label: Label = $StatusLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	items = JsonData.load_dict(ITEMS_PATH)
	main_menu_button.pressed.connect(func() -> void: main_menu_requested.emit())
	previous_memory_button.pressed.connect(func() -> void: previous_memory_requested.emit())
	status_label.modulate.a = 0.0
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
