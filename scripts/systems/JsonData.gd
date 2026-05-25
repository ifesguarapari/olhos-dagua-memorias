extends RefCounted
class_name JsonData


static func load_dict(path: String) -> Dictionary:
	var data: Variant = _load_json(path)
	if typeof(data) == TYPE_DICTIONARY:
		var dict: Dictionary = data
		return dict
	push_error("Era esperado um recurso JSON do tipo Dictionary em %s" % path)
	return {}


static func load_array(path: String) -> Array:
	var data: Variant = _load_json(path)
	if typeof(data) == TYPE_ARRAY:
		var array: Array = data
		return array
	push_error("Era esperado um recurso JSON do tipo Array em %s" % path)
	return []


static func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("Recurso JSON ausente: %s" % path)
		return null

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o recurso JSON: %s" % path)
		return null

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed == null:
		push_error("Recurso JSON inválido: %s" % path)
	return parsed
