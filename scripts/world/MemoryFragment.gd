extends Area2D

var fragment_id := ""
var fragment_title := ""
var dialogue_id := ""
var effects: Dictionary = {}
var time := 0.0


func _ready() -> void:
	_ensure_collision()
	_ensure_label()
	queue_redraw()


func configure(data: Dictionary) -> void:
	fragment_id = str(data.get("id", "memory_fragment"))
	fragment_title = str(data.get("title", "Memória"))
	dialogue_id = str(data.get("dialogue_id", ""))
	effects = data.get("effects", {})
	_ensure_collision()
	_ensure_label()
	queue_redraw()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func interact() -> void:
	if effects.has("memory"):
		GameState.unlock_memory(str(effects["memory"]))
	else:
		GameState.unlock_memory(fragment_id)
	if effects.has("rain_delta"):
		GameState.adjust_rain(float(effects["rain_delta"]))
	if effects.has("emotion") and typeof(effects["emotion"]) == TYPE_DICTIONARY:
		var emotion_delta: Dictionary = effects["emotion"]
		GameState.apply_emotional_delta(emotion_delta)
	if effects.has("quest_step") and typeof(effects["quest_step"]) == TYPE_DICTIONARY:
		var quest_data: Dictionary = effects["quest_step"]
		QuestManager.advance_step(str(quest_data.get("quest_id", "")), int(quest_data.get("step", 0)))
	if dialogue_id != "":
		DialogueManager.start(dialogue_id)
	if effects.has("chapter"):
		GameState.set_chapter(str(effects["chapter"]))
	visible = false
	monitoring = false


func _draw() -> void:
	var pulse := 0.5 + sin(time * 2.4) * 0.5
	var glow := Color("#F0C96A")
	glow.a = 0.22 + pulse * 0.2
	draw_circle(Vector2(0, -4), 25 + pulse * 4.0, glow)

	var shard := PackedVector2Array([
		Vector2(0, -28 - pulse * 2.0),
		Vector2(14, -5),
		Vector2(4, 22 + pulse),
		Vector2(-12, 4)
	])
	draw_colored_polygon(shard, Color("#F7D77A"))
	var outline := shard.duplicate()
	outline.append(shard[0])
	draw_polyline(outline, Color("#8D6D32"), 1.3, true)
	draw_line(Vector2(-4, -14), Vector2(5, 10), Color(1, 1, 1, 0.38), 2.0, true)


func _ensure_collision() -> void:
	if has_node("CollisionShape2D"):
		return
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 32
	collision.shape = shape
	add_child(collision)


func _ensure_label() -> void:
	var label: Label
	if has_node("MemoryLabel"):
		label = get_node("MemoryLabel") as Label
	else:
		label = Label.new()
		label.name = "MemoryLabel"
		label.position = Vector2(-58, -64)
		label.size = Vector2(116, 24)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", Color("#FFF3D7"))
		label.add_theme_color_override("font_shadow_color", Color(0.05, 0.04, 0.04, 0.75))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		add_child(label)
	label.text = fragment_title
