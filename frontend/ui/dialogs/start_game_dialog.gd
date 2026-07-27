extends Control

@onready var _submit_button: Button = %"SubmitButton"

## Show when game starts
func _open() -> void:
	show()

func _ready() -> void:
	_submit_button.pressed.connect(_on_submit_pressed)

func _on_submit_pressed():
	_close()

func _close() -> void:
	State.start_tutorial_round()
	hide()
	Events.game_started.emit()
	Events.starting_round.emit()
