extends Node2D

signal player_spawned(player)

const PLAYER_SCENE := preload("res://scenes/characters/Player.tscn")
const ISO_TILE_SCENE := preload("res://scenes/world/IsoTile.tscn")
const NPC_SCENE := preload("res://scenes/world/NPC.tscn")
const INTERACTABLE_SCENE := preload("res://scenes/world/Interactable.tscn")
const MEMORY_FRAGMENT_SCENE := preload("res://scenes/world/MemoryFragment.tscn")
const CHARACTERS_PATH := "res://data/characters.json"
const TILE_Z_OFFSET := -800
const ACTOR_Z_OFFSET := 800

var map_data: Dictionary = {}
var characters: Dictionary = {}
var tile_size := Vector2(96, 48)
var origin := Vector2(0, 120)
var interactables: Array = []


func _ready() -> void:
	characters = JsonData.load_dict(CHARACTERS_PATH)


func load_map(path: String) -> void:
	map_data = JsonData.load_dict(path)
	if characters.is_empty():
		characters = JsonData.load_dict(CHARACTERS_PATH)
	_clear_map()
	_read_tile_settings()
	_apply_ambient()
	_render_layers()
	_spawn_objects()
	_spawn_player()


func interact_nearest(global_point: Vector2) -> void:
	var nearest: Node2D = get_nearest_interactable(global_point)
	if nearest != null and nearest.has_method("interact"):
		nearest.interact()


func has_interaction_near(global_point: Vector2) -> bool:
	return get_nearest_interactable(global_point) != null


func get_nearest_interactable(global_point: Vector2) -> Node2D:
	var nearest: Node2D
	var nearest_distance := INF
	for object in interactables:
		if object == null or not is_instance_valid(object) or not object.visible:
			continue
		var distance := global_point.distance_to(object.global_position)
		if distance < nearest_distance:
			nearest = object
			nearest_distance = distance

	if nearest_distance <= 86.0:
		return nearest
	return null


func _clear_map() -> void:
	interactables = []
	for child in get_children():
		child.queue_free()


func _read_tile_settings() -> void:
	var raw_size: Array = map_data.get("tile_size", [96, 48])
	if raw_size.size() >= 2:
		tile_size = Vector2(float(raw_size[0]), float(raw_size[1]))
	var raw_origin: Array = map_data.get("origin", [0, 120])
	if raw_origin.size() >= 2:
		origin = Vector2(float(raw_origin[0]), float(raw_origin[1]))


func _apply_ambient() -> void:
	var ambient: Dictionary = map_data.get("ambient", {})
	if ambient.has("rain"):
		GameState.set_rain(float(ambient["rain"]))


func _render_layers() -> void:
	var legend: Dictionary = map_data.get("legend", {})
	var layer_index := 0
	var layers: Array = map_data.get("layers", [])
	for layer in layers:
		if typeof(layer) != TYPE_DICTIONARY:
			continue
		var rows: Array = layer.get("rows", [])
		for y in range(rows.size()):
			var row := str(rows[y])
			for x in range(row.length()):
				var tile_id := row.substr(x, 1)
				if tile_id == ".":
					continue
				var legend_entry: Dictionary = legend.get(tile_id, {"name": tile_id, "color": "#8A765F"})
				var tile = ISO_TILE_SCENE.instantiate()
				tile.position = iso_to_screen(Vector2(x, y)) + Vector2(0, layer_index * 6)
				tile.z_index = int(tile.position.y) + layer_index + TILE_Z_OFFSET
				add_child(tile)
				tile.configure(tile_id, legend_entry, tile_size, layer_index)
		layer_index += 1


func _spawn_objects() -> void:
	var objects: Array = map_data.get("objects", [])
	for object_data in objects:
		if typeof(object_data) != TYPE_DICTIONARY:
			continue
		var type_name := str(object_data.get("type", "interactable"))
		var object: Node2D
		match type_name:
			"npc":
				object = _create_npc(object_data)
			"fragment":
				object = _create_fragment(object_data)
			_:
				object = _create_interactable(object_data)
		if object == null:
			continue
		object.position = iso_to_screen(Vector2(float(object_data.get("x", 0)), float(object_data.get("y", 0)))) + Vector2(0, -18)
		object.z_index = int(object.position.y) + ACTOR_Z_OFFSET
		add_child(object)
		interactables.append(object)


func _spawn_player() -> void:
	var spawn: Dictionary = map_data.get("spawn", {"x": 5, "y": 5})
	var player = PLAYER_SCENE.instantiate()
	player.position = iso_to_screen(Vector2(float(spawn.get("x", 5)), float(spawn.get("y", 5)))) + Vector2(0, -18)
	player.z_index = int(player.position.y) + ACTOR_Z_OFFSET
	add_child(player)
	player_spawned.emit(player)


func _create_npc(data: Dictionary) -> Node2D:
	var npc = NPC_SCENE.instantiate()
	var character_id := str(data.get("character_id", ""))
	var character_data: Dictionary = characters.get(character_id, {})
	npc.configure(data, character_data)
	return npc


func _create_interactable(data: Dictionary) -> Node2D:
	var object = INTERACTABLE_SCENE.instantiate()
	object.configure(data)
	return object


func _create_fragment(data: Dictionary) -> Node2D:
	if GameState.memory_fragments.has(str(data.get("id", ""))):
		return null
	var fragment = MEMORY_FRAGMENT_SCENE.instantiate()
	fragment.configure(data)
	return fragment


func iso_to_screen(tile: Vector2) -> Vector2:
	return origin + Vector2((tile.x - tile.y) * tile_size.x * 0.5, (tile.x + tile.y) * tile_size.y * 0.5)
