extends ParallaxBackground

var palette: Dictionary = {}


func _ready() -> void:
	layer = -20
	_rebuild()


func set_palette(new_palette: Dictionary) -> void:
	palette = new_palette
	if is_inside_tree():
		_rebuild()


func _rebuild() -> void:
	for child in get_children():
		child.queue_free()

	var colors: Array = palette.get("backdrop", ["#D7C8A8", "#9BB2A1", "#6F8587"])
	var viewport_size := get_viewport().get_visible_rect().size
	for i in range(colors.size()):
		var layer_node := ParallaxLayer.new()
		layer_node.motion_scale = Vector2(0.05 + float(i) * 0.07, 0.04 + float(i) * 0.03)
		add_child(layer_node)

		var wash := ColorRect.new()
		wash.color = Color.from_string(str(colors[i]), Color("#D7C8A8")).lerp(Color(1, 1, 1), 0.08 * float(i))
		wash.position = Vector2(-viewport_size.x * 0.5, -viewport_size.y * 0.5)
		wash.size = viewport_size * 2.2
		wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer_node.add_child(wash)

		var symbols := BackdropSymbols.new()
		symbols.size = viewport_size * 2.2
		symbols.position = wash.position
		symbols.symbol_color = Color.from_string(str(palette.get("memory", "#F0C96A")), Color("#F0C96A"))
		symbols.symbol_color.a = 0.06 + float(i) * 0.025
		layer_node.add_child(symbols)


class BackdropSymbols:
	extends Control

	var symbol_color := Color(1, 1, 1, 0.08)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in range(10):
			var x: float = 120.0 + fmod(float(i * 173), max(size.x, 1.0))
			var y: float = 80.0 + fmod(float(i * 97), max(size.y, 1.0))
			var radius: float = 34.0 + float(i % 4) * 13.0
			draw_arc(Vector2(x, y), radius, 0.2, 2.8, 24, symbol_color, 3.0, true)
			draw_arc(Vector2(x + radius * 0.45, y - 6), radius * 0.6, 2.6, 5.7, 20, symbol_color, 3.0, true)
