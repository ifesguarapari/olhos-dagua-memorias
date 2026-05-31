extends Control


func _draw() -> void:
	var sky: Color = Color("#8FB6D9")
	var earth: Color = Color("#4F6F8A")
	draw_rect(Rect2(Vector2.ZERO, size), sky, true)
	var horizon_y: float = size.y * 0.62
	draw_rect(Rect2(Vector2(0, horizon_y), Vector2(size.x, size.y - horizon_y)), earth, true)
	for i in range(18):
		var x: float = fmod(float(i * 137), max(size.x, 1.0))
		var y: float = 110.0 + sin(float(i) * 1.7) * 44.0
		var color: Color = Color("#F4FAFF")
		color.a = 0.08
		draw_circle(Vector2(x, y), 46.0 + float(i % 4) * 18.0, color)
	var river: PackedVector2Array = PackedVector2Array([
		Vector2(size.x * 0.38, size.y),
		Vector2(size.x * 0.48, horizon_y),
		Vector2(size.x * 0.56, horizon_y),
		Vector2(size.x * 0.68, size.y)
	])
	draw_colored_polygon(river, Color(0.47, 0.66, 0.79, 0.42))
