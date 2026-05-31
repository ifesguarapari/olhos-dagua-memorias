extends Control

signal resume_requested
signal save_requested
signal load_requested
signal reset_requested
signal main_menu_requested

@onready var resume_button: Button = $Panel/Margin/VBox/ResumeButton
@onready var save_button: Button = $Panel/Margin/VBox/SaveButton
@onready var load_button: Button = $Panel/Margin/VBox/LoadButton
@onready var reset_button: Button = $Panel/Margin/VBox/ResetButton
@onready var main_menu_button: Button = $Panel/Margin/VBox/MainMenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resume_button.pressed.connect(func() -> void: resume_requested.emit())
	save_button.pressed.connect(func() -> void: save_requested.emit())
	load_button.pressed.connect(func() -> void: load_requested.emit())
	reset_button.pressed.connect(func() -> void: reset_requested.emit())
	main_menu_button.pressed.connect(func() -> void: main_menu_requested.emit())


func show_menu() -> void:
	_fit_to_viewport()
	visible = true


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size
