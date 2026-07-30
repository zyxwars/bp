extends Control

@onready var _title_label: Label = $Dialog/Control/Title/MarginContainer/HBoxContainer/Title
@onready var _hint_label: Label = $Dialog/MarginContainer/VBoxContainer/Content/HintLabel
@onready var _submit_button: Button = %"SubmitButton"

## Show when player needs to confirm attack phase
func _open() -> void:
	if State.is_tutorial_round:
		_title_label.text = "Attack Phase"
		_hint_label.text = "Exploration choices are locked in. Next a random attacker is chosen."
		_submit_button.text = "Start Attack"
	else:
		_title_label.text = "Attack Phase"
		_hint_label.text = "Press 'Continue' to start attack phase."
		_submit_button.text = "Continue"

	show()

func _close():
	Events.starting_attack_phase.emit()
	hide()


func _ready() -> void:
	Events.exploration_decided.connect(_open)
	_submit_button.pressed.connect(_close)
	hide()
