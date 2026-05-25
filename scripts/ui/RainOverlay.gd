extends Control

var palette: Dictionary = {}
var time := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size
	queue_redraw()


func set_palette(new_palette: Dictionary) -> void:
	palette = new_palette
	queue_redraw()


func _process(delta: float) -> void:
	time += delta
	if visible and GameState.rain_level > 0.02:
		queue_redraw()


func _draw() -> void:
	var rain: float = GameState.rain_level
	if rain <= 0.02:
		return
	var drop_count: int = int(24 + rain * 120.0)
	var rain_color: Color = Color.from_string(str(palette.get("ui", "#FFF2D6")), Color("#FFF2D6"))
	rain_color.a = 0.08 + rain * 0.22
	for i in range(drop_count):
		var x: float = fmod(float(i * 83) + time * (18.0 + rain * 28.0), size.x + 90.0) - 45.0
		var y: float = fmod(float(i * 47) + time * (140.0 + rain * 180.0), size.y + 110.0) - 55.0
		var length: float = 16.0 + rain * 18.0 + float(i % 5)
		draw_line(Vector2(x, y), Vector2(x - 9.0, y + length), rain_color, 1.0 + rain, true)

	if rain > 0.5:
		var wash: Color = Color.from_string(str(palette.get("shadow", "#334047")), Color("#334047"))
		wash.a = (rain - 0.5) * 0.18
		draw_rect(Rect2(Vector2.ZERO, size), wash, true)
