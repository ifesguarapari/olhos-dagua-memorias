extends Node

signal state_changed
signal inventory_changed
signal memory_unlocked(fragment_id)
signal emotional_state_changed(emotional_state)
signal chapter_changed(chapter_id)
signal game_reset

const SAVE_PATH := "user://savegame.json"
const DEFAULT_CHAPTER := "chapter_01"

var current_chapter := DEFAULT_CHAPTER
var memory_fragments: Array = []
var inventory: Array = []
var flags: Dictionary = {}
var choices: Dictionary = {}
var active_quests: Dictionary = {}
var completed_quests: Array = []
var quest_steps: Dictionary = {}
var hunger := 36.0
var stamina := 100.0
var rain_level := 0.55
var emotional_state: Dictionary = {}
var touch_vector := Vector2.ZERO


func _ready() -> void:
	reset_runtime()


func reset_runtime() -> void:
	current_chapter = DEFAULT_CHAPTER
	memory_fragments = []
	inventory = []
	flags = {}
	choices = {}
	active_quests = {}
	completed_quests = []
	quest_steps = {}
	hunger = 36.0
	stamina = 100.0
	rain_level = 0.55
	emotional_state = {
		"tone": "seeking",
		"warmth": 35.0,
		"clarity": 8.0,
		"ache": 24.0
	}
	touch_vector = Vector2.ZERO
	state_changed.emit()
	emotional_state_changed.emit(emotional_state)


func reset_game() -> void:
	reset_runtime()
	game_reset.emit()


func to_dict() -> Dictionary:
	return {
		"current_chapter": current_chapter,
		"memory_fragments": memory_fragments,
		"inventory": inventory,
		"flags": flags,
		"choices": choices,
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"quest_steps": quest_steps,
		"hunger": hunger,
		"stamina": stamina,
		"rain_level": rain_level,
		"emotional_state": emotional_state
	}


func apply_dict(data: Dictionary) -> void:
	current_chapter = str(data.get("current_chapter", DEFAULT_CHAPTER))
	memory_fragments = _as_array(data.get("memory_fragments", []))
	inventory = _as_array(data.get("inventory", []))
	flags = _as_dictionary(data.get("flags", {}))
	choices = _as_dictionary(data.get("choices", {}))
	active_quests = _as_dictionary(data.get("active_quests", {}))
	completed_quests = _as_array(data.get("completed_quests", []))
	quest_steps = _as_dictionary(data.get("quest_steps", {}))
	hunger = float(data.get("hunger", 36.0))
	stamina = float(data.get("stamina", 100.0))
	rain_level = clamp(float(data.get("rain_level", 0.55)), 0.0, 1.0)
	emotional_state = _as_dictionary(data.get("emotional_state", {
		"tone": "seeking",
		"warmth": 35.0,
		"clarity": 8.0,
		"ache": 24.0
	}))
	state_changed.emit()
	inventory_changed.emit()
	emotional_state_changed.emit(emotional_state)
	chapter_changed.emit(current_chapter)


func save_game() -> bool:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível escrever o arquivo de salvamento: %s" % SAVE_PATH)
		return false
	file.store_string(JSON.stringify(to_dict(), "\t"))
	return true


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível ler o arquivo de salvamento: %s" % SAVE_PATH)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("O arquivo de salvamento não contém JSON válido.")
		return false
	apply_dict(parsed)
	return true


func set_chapter(chapter_id: String) -> void:
	if chapter_id == "" or chapter_id == current_chapter:
		return
	current_chapter = chapter_id
	chapter_changed.emit(current_chapter)
	state_changed.emit()


func unlock_memory(fragment_id: String) -> void:
	if fragment_id == "" or memory_fragments.has(fragment_id):
		return
	memory_fragments.append(fragment_id)
	apply_emotional_delta({"clarity": 1})
	memory_unlocked.emit(fragment_id)
	state_changed.emit()


func add_inventory_item(item_id: String) -> void:
	if item_id == "" or inventory.has(item_id):
		return
	inventory.append(item_id)
	inventory_changed.emit()
	state_changed.emit()


func has_item(item_id: String) -> bool:
	return inventory.has(item_id)


func set_flag(flag_name: String, value: Variant = true) -> void:
	if flag_name == "":
		return
	flags[flag_name] = value
	state_changed.emit()


func register_choice(choice_id: String, value: Variant = true) -> void:
	if choice_id == "":
		return
	choices[choice_id] = value
	state_changed.emit()


func adjust_hunger(delta: float) -> void:
	hunger = clamp(hunger + delta, 0.0, 100.0)
	if hunger >= 68.0:
		emotional_state["tone"] = "hungry"
	state_changed.emit()
	emotional_state_changed.emit(emotional_state)


func adjust_stamina(delta: float) -> void:
	stamina = clamp(stamina + delta, 0.0, 100.0)
	state_changed.emit()


func spend_stamina(amount: float) -> void:
	var hunger_multiplier: float = 1.0 + hunger / 140.0
	adjust_stamina(-amount * hunger_multiplier)


func set_touch_vector(vector: Vector2) -> void:
	touch_vector = vector.limit_length(1.0)


func adjust_rain(delta: float) -> void:
	rain_level = clamp(rain_level + delta, 0.0, 1.0)
	state_changed.emit()


func set_rain(value: float) -> void:
	rain_level = clamp(value, 0.0, 1.0)
	state_changed.emit()


func apply_emotional_delta(delta: Dictionary) -> void:
	for key in ["warmth", "clarity", "ache"]:
		if delta.has(key):
			emotional_state[key] = clamp(float(emotional_state.get(key, 0.0)) + float(delta[key]), 0.0, 100.0)
	if delta.has("tone"):
		emotional_state["tone"] = str(delta["tone"])
	emotional_state_changed.emit(emotional_state)
	state_changed.emit()


func start_quest(quest_id: String) -> void:
	if quest_id == "" or completed_quests.has(quest_id):
		return
	active_quests[quest_id] = true
	if not quest_steps.has(quest_id):
		quest_steps[quest_id] = 0
	state_changed.emit()


func advance_quest(quest_id: String, step: int) -> void:
	if quest_id == "":
		return
	start_quest(quest_id)
	quest_steps[quest_id] = max(int(quest_steps.get(quest_id, 0)), step)
	state_changed.emit()


func complete_quest(quest_id: String) -> void:
	if quest_id == "" or completed_quests.has(quest_id):
		return
	active_quests.erase(quest_id)
	completed_quests.append(quest_id)
	state_changed.emit()


func get_dialogue_tone() -> String:
	if hunger >= 68.0:
		return "hungry"
	return str(emotional_state.get("tone", "seeking"))


func _as_array(value: Variant) -> Array:
	if typeof(value) == TYPE_ARRAY:
		var result: Array = value
		return result.duplicate(true)
	return []


func _as_dictionary(value: Variant) -> Dictionary:
	if typeof(value) == TYPE_DICTIONARY:
		var result: Dictionary = value
		return result.duplicate(true)
	return {}
