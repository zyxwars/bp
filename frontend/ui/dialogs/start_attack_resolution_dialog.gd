extends Control

const GOLD_ICON := "[img width=18 height=18 color=#000000]res://assets/icons/gold.svg[/img]"

@onready var _title_label: Label = $Dialog/Control/Title/MarginContainer/HBoxContainer/Title
@onready var _hint_label: RichTextLabel = $Dialog/MarginContainer/VBoxContainer/Content/HintLabel
@onready var _submit_button: Button = %"SubmitButton"

## Show when player needs to confirm attack resolution
func _open() -> void:
	if State.is_tutorial_round:
		_title_label.text = "Combat Resolution"
		_hint_label.parse_bbcode("The side with more home ships wins, tie-breaker goes to defenders.\nAfter combat, all players collect gold %s from their exploring ships (1 gold %s per ship sent).\nAll ships return home and next round starts." % [GOLD_ICON, GOLD_ICON])
		_submit_button.text = "Resolve Combat"
	else:
		_title_label.text = "Combat"
		_hint_label.parse_bbcode("Press 'Continue' to start combat")
		_submit_button.text = "Continue"

	show()


func _close() -> void:
	Events.starting_attack_resolution.emit()
	hide()


func _ready() -> void:
	Events.attack_sides_decided.connect(_open)
	_submit_button.pressed.connect(_close)
	hide()
