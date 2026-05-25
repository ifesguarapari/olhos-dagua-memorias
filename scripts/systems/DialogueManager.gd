extends Node

signal dialogue_started(dialogue_id)
signal line_changed(line_data)
signal dialogue_ended(dialogue_id)
signal choice_committed(dialogue_id, choice_text)

const DIALOGUES_PATH := "res://data/dialogues.json"

var dialogues: Dictionary = {}
var current_dialogue_id := ""
var current_node_id := ""
var is_active := false
var requirement_blocked := false


func _ready() -> void:
	dialogues = JsonData.load_dict(DIALOGUES_PATH)


func start(dialogue_id: String) -> bool:
	if not dialogues.has(dialogue_id):
		push_warning("ID de diálogo desconhecido: %s" % dialogue_id)
		return false

	var dialogue: Dictionary = dialogues[dialogue_id]
	current_dialogue_id = dialogue_id
	current_node_id = str(dialogue.get("start", "start"))
	is_active = true
	dialogue_started.emit(dialogue_id)
	_emit_current_line()
	return true


func start_single_line(dialogue_id: String, speaker: String, body: String) -> void:
	current_dialogue_id = dialogue_id
	current_node_id = "__single_line"
	is_active = true
	requirement_blocked = false
	dialogue_started.emit(dialogue_id)
	var line_data: Dictionary = {
		"speaker": speaker,
		"body": body,
		"end": true
	}
	line_changed.emit(line_data)


func advance() -> void:
	if not is_active:
		return
	if requirement_blocked:
		requirement_blocked = false
		_emit_current_line()
		return

	var node: Dictionary = _raw_current_node()
	if node.is_empty():
		end()
		return
	if node.has("choices"):
		_emit_current_line()
		return
	if bool(node.get("end", false)):
		end()
		return
	if node.has("next"):
		current_node_id = str(node["next"])
		_emit_current_line()
	else:
		end()


func choose(choice_index: int) -> void:
	if not is_active:
		return

	var node: Dictionary = _raw_current_node()
	var choices: Array = node.get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		return

	var choice: Dictionary = choices[choice_index]
	var effects: Dictionary = choice.get("effects", {})
	if effects.has("requires_item") and not GameState.has_item(str(effects["requires_item"])):
		_end_with_requirement(str(effects["requires_item"]))
		return

	_apply_effects(effects)
	choice_committed.emit(current_dialogue_id, str(choice.get("text", "")))
	GameState.register_choice("%s:%s" % [current_dialogue_id, str(choice.get("text", ""))], true)

	if choice.has("next"):
		current_node_id = str(choice["next"])
		_emit_current_line()
	else:
		end()


func end() -> void:
	var ended_id: String = current_dialogue_id
	current_dialogue_id = ""
	current_node_id = ""
	is_active = false
	requirement_blocked = false
	dialogue_ended.emit(ended_id)


func get_current_line() -> Dictionary:
	return _resolved_node(_raw_current_node())


func _emit_current_line() -> void:
	var node: Dictionary = get_current_line()
	if node.is_empty():
		end()
		return
	line_changed.emit(node)


func _raw_current_node() -> Dictionary:
	if current_dialogue_id == "" or not dialogues.has(current_dialogue_id):
		return {}
	var dialogue: Dictionary = dialogues[current_dialogue_id]
	var nodes: Dictionary = dialogue.get("nodes", {})
	return nodes.get(current_node_id, {})


func _resolved_node(node: Dictionary) -> Dictionary:
	var resolved: Dictionary = node.duplicate(true)
	if GameState.get_dialogue_tone() == "hungry" and resolved.has("hunger_body"):
		resolved["body"] = resolved["hunger_body"]
	return resolved


func _apply_effects(effects: Dictionary) -> void:
	if effects.has("memory"):
		GameState.unlock_memory(str(effects["memory"]))
	if effects.has("inventory_add"):
		GameState.add_inventory_item(str(effects["inventory_add"]))
	if effects.has("hunger_delta"):
		GameState.adjust_hunger(float(effects["hunger_delta"]))
	if effects.has("stamina_delta"):
		GameState.adjust_stamina(float(effects["stamina_delta"]))
	if effects.has("rain_delta"):
		GameState.adjust_rain(float(effects["rain_delta"]))
	if effects.has("emotion") and typeof(effects["emotion"]) == TYPE_DICTIONARY:
		var emotion_delta: Dictionary = effects["emotion"]
		GameState.apply_emotional_delta(emotion_delta)
	if effects.has("flag"):
		GameState.set_flag(str(effects["flag"]), true)
	if effects.has("quest_step") and typeof(effects["quest_step"]) == TYPE_DICTIONARY:
		var quest_data: Dictionary = effects["quest_step"]
		_call_quest_manager("advance_step", [str(quest_data.get("quest_id", "")), int(quest_data.get("step", 0))])
	if effects.has("quest_complete"):
		_call_quest_manager("complete_quest", [str(effects["quest_complete"])])
	if effects.has("chapter"):
		GameState.set_chapter(str(effects["chapter"]))


func _end_with_requirement(item_id: String) -> void:
	var item_name: String = _item_name(item_id)
	requirement_blocked = true
	line_changed.emit({
		"speaker": "Conceição",
		"body": "Esta memória pede %s primeiro." % item_name,
		"end": true
	})


func _item_name(item_id: String) -> String:
	match item_id:
		"iron_spoon":
			return "a colher de ferro"
		"charcoal_pencil":
			return "o lápis de carvão"
		"cloth_doll":
			return "a boneca de pano"
		"dry_corn":
			return "o milho seco"
		"yellow_ribbon":
			return "a fita amarela"
		"river_stone":
			return "a pedra do rio"
		"ticket_stub":
			return "o pedaço de bilhete"
		"blue_thread":
			return "a linha azul"
		_:
			return item_id.replace("_", " ")


func _call_quest_manager(method_name: StringName, arguments: Array) -> void:
	var quest_manager: Node = get_node_or_null("/root/QuestManager")
	if quest_manager == null:
		push_warning("O autoload QuestManager não está disponível para o efeito de diálogo '%s'." % method_name)
		return
	quest_manager.callv(method_name, arguments)
