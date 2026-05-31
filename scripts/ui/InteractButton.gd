extends Control

signal interact_requested

var available := false

@onready var button: Button = $Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	button.pressed.connect(_on_button_pressed)


func _process(_delta: float) -> void:
	if button != null:
		button.disabled = DialogueManager.is_active or not available
		var button_color: Color = button.modulate
		button_color.a = 0.48 if button.disabled else 1.0
		button.modulate = button_color
	visible = available


func _fit_to_viewport() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2(max(20.0, viewport_size.x - 190.0), max(20.0, viewport_size.y - 104.0))
	size = Vector2(168, 72)


func _on_button_pressed() -> void:
	if DialogueManager.is_active or not available:
		return
	interact_requested.emit()


func set_available(value: bool) -> void:
	available = value
	visible = available
