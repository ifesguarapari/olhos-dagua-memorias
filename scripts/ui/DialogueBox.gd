extends Control

@onready var speaker_label: Label = $DialoguePanel/Margin/VBox/SpeakerLabel
@onready var body_label: Label = $DialoguePanel/Margin/VBox/BodyLabel
@onready var choices_box: VBoxContainer = $DialoguePanel/Margin/VBox/ChoicesBox
@onready var continue_button: Button = $DialoguePanel/Margin/VBox/ContinueButton
@onready var choice_button_template: Button = $ChoiceButtonTemplate

var current_has_choices := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	continue_button.pressed.connect(func() -> void: DialogueManager.advance())
	visible = false
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.line_changed.connect(_on_line_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or current_has_choices:
		return
	if event.is_action_pressed("interact"):
		DialogueManager.advance()
		get_viewport().set_input_as_handled()


func _fit_to_viewport() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _on_dialogue_started(_dialogue_id: String) -> void:
	visible = true


func _on_line_changed(line_data: Dictionary) -> void:
	visible = true
	speaker_label.text = str(line_data.get("speaker", ""))
	body_label.text = str(line_data.get("body", ""))

	for child in choices_box.get_children():
		child.queue_free()

	var choices: Array = line_data.get("choices", [])
	current_has_choices = choices.size() > 0
	continue_button.visible = not current_has_choices

	for i in range(choices.size()):
		var choice: Dictionary = choices[i]
		var button := _make_button(str(choice.get("text", "...")))
		button.pressed.connect(_on_choice_pressed.bind(i))
		choices_box.add_child(button)


func _on_dialogue_ended(_dialogue_id: String) -> void:
	visible = false
	current_has_choices = false


func _on_choice_pressed(index: int) -> void:
	DialogueManager.choose(index)


func _make_button(text: String) -> Button:
	var button := choice_button_template.duplicate() as Button
	button.text = text
	button.visible = true
	return button
