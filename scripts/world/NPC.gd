extends Area2D

var character_id := ""
var dialogue_id := ""
var display_name := ""
var palette: Array = []


func _ready() -> void:
	_ensure_collision()
	_ensure_label()
	queue_redraw()


func configure(data: Dictionary, character_data: Dictionary) -> void:
	character_id = str(data.get("character_id", ""))
	dialogue_id = str(data.get("dialogue_id", ""))
	display_name = str(data.get("label", character_data.get("name", character_id)))
	palette = character_data.get("palette", ["#241A17", "#70432F", "#D4A15F", "#4D5D75"])
	_ensure_collision()
	_ensure_label()
	queue_redraw()


func interact() -> void:
	if dialogue_id != "":
		DialogueManager.start(dialogue_id)


func _draw() -> void:
	var hair := Color.from_string(str(palette[0] if palette.size() > 0 else "#241A17"), Color("#241A17"))
	var skin := Color.from_string(str(palette[1] if palette.size() > 1 else "#70432F"), Color("#70432F"))
	var cloth := Color.from_string(str(palette[3] if palette.size() > 3 else "#4D5D75"), Color("#4D5D75"))
	var accent := Color.from_string(str(palette[2] if palette.size() > 2 else "#D4A15F"), Color("#D4A15F"))

	_draw_ellipse(Vector2(-17, 17), Vector2(34, 11), Color(0.06, 0.06, 0.06, 0.22))
	var body := PackedVector2Array([
		Vector2(-13, 14),
		Vector2(-7, -8),
		Vector2(7, -8),
		Vector2(14, 14),
		Vector2(7, 20),
		Vector2(-7, 20)
	])
	draw_colored_polygon(body, cloth)
	var outline := body.duplicate()
	outline.append(body[0])
	draw_polyline(outline, Color(0.1, 0.1, 0.1, 0.28), 1.0, true)

	draw_circle(Vector2(0, -22), 13, skin)
	draw_circle(Vector2(0, -27), 14, hair)
	draw_arc(Vector2(0, -24), 14, 0.15, 3.0, 18, hair, 6.0, true)
	draw_line(Vector2(-8, -9), Vector2(8, -9), accent, 3.0, true)


func _ensure_collision() -> void:
	if has_node("CollisionShape2D"):
		return
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30
	collision.shape = shape
	collision.position = Vector2(0, 0)
	add_child(collision)


func _ensure_label() -> void:
	var label: Label
	if has_node("NameLabel"):
		label = get_node("NameLabel") as Label
	else:
		label = Label.new()
		label.name = "NameLabel"
		label.position = Vector2(-42, -62)
		label.size = Vector2(84, 24)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 12)
		label.add_theme_color_override("font_color", Color("#FFF3D7"))
		label.add_theme_color_override("font_shadow_color", Color(0.05, 0.04, 0.04, 0.65))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		add_child(label)
	label.text = display_name


func _draw_ellipse(top_left: Vector2, ellipse_size: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(top_left + ellipse_size * 0.5 + Vector2(cos(angle) * ellipse_size.x * 0.5, sin(angle) * ellipse_size.y * 0.5))
	draw_colored_polygon(points, color)
