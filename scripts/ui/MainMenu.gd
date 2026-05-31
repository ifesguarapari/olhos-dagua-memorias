extends Control

signal start_requested
signal load_requested
signal save_requested
signal reset_requested

@onready var start_button: Button = $Buttons/StartButton
@onready var load_button: Button = $Buttons/LoadButton
@onready var save_button: Button = $Buttons/SaveButton
@onready var reset_button: Button = $Buttons/ResetButton
@onready var status_label: Label = $StatusLabel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	start_button.pressed.connect(func() -> void: start_requested.emit())
	load_button.pressed.connect(func() -> void: load_requested.emit())
	save_button.pressed.connect(func() -> void: save_requested.emit())
	reset_button.pressed.connect(func() -> void: reset_requested.emit())


func set_status(message: String) -> void:
	if status_label != null:
		status_label.text = message


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size
