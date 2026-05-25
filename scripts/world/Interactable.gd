extends Area2D

var interaction_id := ""
var dialogue_id := ""
var display_label := ""
var visual := "object"
var effects: Dictionary = {}
var required_item := ""
var locked_dialogue_id := ""


func _ready() -> void:
	_ensure_collision()
	_ensure_label()
	queue_redraw()


func configure(data: Dictionary) -> void:
	interaction_id = str(data.get("id", "object"))
	dialogue_id = str(data.get("dialogue_id", ""))
	display_label = str(data.get("label", interaction_id))
	visual = str(data.get("visual", "object"))
	effects = data.get("effects", {})
	required_item = str(data.get("required_item", ""))
	locked_dialogue_id = str(data.get("locked_dialogue_id", ""))
	_ensure_collision()
	_ensure_label()
	queue_redraw()


func interact() -> void:
	if required_item != "" and not GameState.has_item(required_item):
		if locked_dialogue_id != "":
			DialogueManager.start(locked_dialogue_id)
		return
	_apply_effects(effects)
	GameState.set_flag("interacted_%s" % interaction_id, true)
	if dialogue_id != "":
		DialogueManager.start(dialogue_id)


func _draw() -> void:
	_draw_ellipse(Vector2(-20, 16), Vector2(40, 12), Color(0.06, 0.05, 0.05, 0.18))
	match visual:
		"pan":
			_draw_pan()
		"water":
			_draw_water()
		"charcoal":
			_draw_charcoal()
		"corn":
			_draw_corn()
		"paper":
			_draw_paper()
		"stone":
			_draw_stone()
		"ribbon":
			_draw_ribbon()
		"box":
			_draw_box()
		_:
			_draw_object()


func _apply_effects(effect_data: Dictionary) -> void:
	if effect_data.has("memory"):
		GameState.unlock_memory(str(effect_data["memory"]))
	if effect_data.has("inventory_add"):
		GameState.add_inventory_item(str(effect_data["inventory_add"]))
	if effect_data.has("hunger_delta"):
		GameState.adjust_hunger(float(effect_data["hunger_delta"]))
	if effect_data.has("stamina_delta"):
		GameState.adjust_stamina(float(effect_data["stamina_delta"]))
	if effect_data.has("rain_delta"):
		GameState.adjust_rain(float(effect_data["rain_delta"]))
	if effect_data.has("emotion") and typeof(effect_data["emotion"]) == TYPE_DICTIONARY:
		var emotion_delta: Dictionary = effect_data["emotion"]
		GameState.apply_emotional_delta(emotion_delta)
	if effect_data.has("quest_step") and typeof(effect_data["quest_step"]) == TYPE_DICTIONARY:
		var quest_data: Dictionary = effect_data["quest_step"]
		QuestManager.advance_step(str(quest_data.get("quest_id", "")), int(quest_data.get("step", 0)))
	if effect_data.has("quest_complete"):
		QuestManager.complete_quest(str(effect_data["quest_complete"]))
	if effect_data.has("chapter"):
		GameState.set_chapter(str(effect_data["chapter"]))


func _ensure_collision() -> void:
	if has_node("CollisionShape2D"):
		return
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 28
	collision.shape = shape
	add_child(collision)


func _ensure_label() -> void:
	var label: Label
	if has_node("ObjectLabel"):
		label = get_node("ObjectLabel") as Label
	else:
		label = Label.new()
		label.name = "ObjectLabel"
		label.position = Vector2(-50, -46)
		label.size = Vector2(100, 22)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", Color("#FFF3D7"))
		label.add_theme_color_override("font_shadow_color", Color(0.05, 0.04, 0.04, 0.7))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		add_child(label)
	label.text = display_label


func _draw_pan() -> void:
	_draw_ellipse(Vector2(-21, -10), Vector2(42, 20), Color("#403B37"))
	_draw_ellipse(Vector2(-16, -8), Vector2(32, 13), Color("#9B9384"))
	draw_line(Vector2(18, -3), Vector2(31, -8), Color("#403B37"), 4.0, true)


func _draw_water() -> void:
	_draw_ellipse(Vector2(-23, -10), Vector2(46, 22), Color("#6C91A0"))
	_draw_ellipse(Vector2(-13, -7), Vector2(26, 10), Color(1, 1, 1, 0.2))


func _draw_charcoal() -> void:
	draw_line(Vector2(-14, 4), Vector2(16, -8), Color("#2C2420"), 6.0, true)
	draw_line(Vector2(-8, 1), Vector2(20, -10), Color("#59463A"), 2.0, true)


func _draw_corn() -> void:
	for i in range(5):
		draw_circle(Vector2(-10 + i * 5, -2 + sin(float(i)) * 4), 4, Color("#D8A64D"))


func _draw_paper() -> void:
	var paper := PackedVector2Array([
		Vector2(-13, -14),
		Vector2(16, -10),
		Vector2(12, 12),
		Vector2(-16, 9)
	])
	draw_colored_polygon(paper, Color("#E7D6B8"))
	var outline := paper.duplicate()
	outline.append(paper[0])
	draw_polyline(outline, Color("#6B5A4E"), 1.0, true)


func _draw_stone() -> void:
	_draw_ellipse(Vector2(-16, -10), Vector2(32, 23), Color("#6F665D"))
	draw_line(Vector2(-8, -1), Vector2(8, -5), Color(1, 1, 1, 0.16), 1.0, true)


func _draw_ribbon() -> void:
	var ribbon := PackedVector2Array([
		Vector2(-18, -8),
		Vector2(4, -13),
		Vector2(18, -3),
		Vector2(4, 8),
		Vector2(-18, 4)
	])
	draw_colored_polygon(ribbon, Color("#F4CC67"))
	draw_line(Vector2(-17, -2), Vector2(16, 1), Color("#A7792E"), 1.0, true)


func _draw_box() -> void:
	var box := PackedVector2Array([
		Vector2(-18, -6),
		Vector2(0, -16),
		Vector2(18, -6),
		Vector2(18, 12),
		Vector2(-18, 12)
	])
	draw_colored_polygon(box, Color("#7B6558"))
	draw_line(Vector2(-18, -6), Vector2(18, -6), Color("#493A33"), 2.0, true)


func _draw_object() -> void:
	draw_circle(Vector2.ZERO, 14, Color("#E0B46A"))


func _draw_ellipse(top_left: Vector2, ellipse_size: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(28):
		var angle := TAU * float(i) / 28.0
		points.append(top_left + ellipse_size * 0.5 + Vector2(cos(angle) * ellipse_size.x * 0.5, sin(angle) * ellipse_size.y * 0.5))
	draw_colored_polygon(points, color)
