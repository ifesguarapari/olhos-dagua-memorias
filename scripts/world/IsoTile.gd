extends Node2D

var tile_id := "."
var tile_name := ""
var tile_color := Color(0, 0, 0, 0)
var tile_size := Vector2(96, 48)
var layer_offset := 0


func configure(id: String, legend_entry: Dictionary, size: Vector2, offset: int = 0) -> void:
	tile_id = id
	tile_name = str(legend_entry.get("name", id))
	tile_color = Color.from_string(str(legend_entry.get("color", "#00000000")), Color(0, 0, 0, 0))
	tile_size = size
	layer_offset = offset
	queue_redraw()


func _draw() -> void:
	if tile_color.a <= 0.0:
		return
	var half_w := tile_size.x * 0.5
	var half_h := tile_size.y * 0.5
	var points := PackedVector2Array([
		Vector2(0, -half_h),
		Vector2(half_w, 0),
		Vector2(0, half_h),
		Vector2(-half_w, 0)
	])
	var softened := tile_color.lightened(0.05 + float(layer_offset) * 0.03)
	draw_colored_polygon(points, softened)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, Color(0.12, 0.12, 0.12, 0.16), 1.0, true)
	_draw_watercolor_grain(points)


func _draw_watercolor_grain(points: PackedVector2Array) -> void:
	var grain_color := Color(1, 1, 1, 0.045)
	for i in range(4):
		var t := float(i + 1) / 5.0
		var left := points[3].lerp(points[0], t)
		var right := points[2].lerp(points[1], t)
		draw_line(left, right, grain_color, 1.0, true)
