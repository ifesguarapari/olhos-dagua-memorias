extends Node

signal quest_updated(quest_id)

const QUESTS_PATH := "res://data/quests.json"

var quests: Dictionary = {}


func _ready() -> void:
	quests = JsonData.load_dict(QUESTS_PATH)


func start_quest(quest_id: String) -> void:
	if not quests.has(quest_id):
		push_warning("ID de missão desconhecido: %s" % quest_id)
		return
	GameState.start_quest(quest_id)
	quest_updated.emit(quest_id)


func advance_step(quest_id: String, step: int) -> void:
	if not quests.has(quest_id):
		return
	GameState.advance_quest(quest_id, step)
	quest_updated.emit(quest_id)


func complete_quest(quest_id: String) -> void:
	if not quests.has(quest_id):
		return
	GameState.complete_quest(quest_id)
	var quest: Dictionary = quests[quest_id]
	var completion_memory: String = str(quest.get("completion_memory", ""))
	if completion_memory != "":
		GameState.unlock_memory(completion_memory)
	quest_updated.emit(quest_id)


func get_visible_quests() -> Array:
	var visible: Array = []
	for quest_id in GameState.active_quests.keys():
		if not quests.has(quest_id):
			continue
		var quest: Dictionary = quests[quest_id]
		var steps: Array = quest.get("steps", [])
		var step_index: int = int(GameState.quest_steps.get(quest_id, 0))
		visible.append({
			"id": quest_id,
			"title": str(quest.get("title", quest_id)),
			"chapter": str(quest.get("chapter", "")),
			"summary": str(quest.get("summary", "")),
			"step_index": step_index,
			"current_step": str(steps[min(step_index, max(steps.size() - 1, 0))]) if steps.size() > 0 else ""
		})
	return visible


func get_primary_objective() -> String:
	var visible: Array = get_visible_quests()
	if visible.is_empty():
		return "Siga a chuva e escute a memória."
	for quest in visible:
		if typeof(quest) == TYPE_DICTIONARY and str(quest.get("chapter", "")) == GameState.current_chapter:
			return str(quest.get("current_step", "Siga a chuva e escute a memória."))
	var primary: Dictionary = visible[0]
	return str(primary.get("current_step", "Siga a chuva e escute a memória."))
