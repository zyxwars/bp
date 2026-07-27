extends Control

enum DialogMode {
	START_ROUND,
	COMPLETE_TUTORIAL,
}

@onready var _bottom_left_dialog: Dialog = %BottomLeftDialog
@onready var _bottom_left_hint_label: Label = %BottomLeftHintLabel
@onready var _bottom_left_submit_button: Button = %BottomLeftSubmitButton
@onready var _center_dialog: Dialog = %CenterDialog
@onready var _center_hint_label: Label = %CenterHintLabel
@onready var _center_submit_button: Button = %CenterSubmitButton

var _mode := DialogMode.START_ROUND

func _hide_dialogs() -> void:
	for dialog in [_bottom_left_dialog, _center_dialog]:
		dialog.hide()

func _set_dialog_content(hint_label: Label, submit_button: Button, message: String, button_text: String) -> void:
	hint_label.text = message
	submit_button.text = button_text

func _connect_submit_buttons() -> void:
	_bottom_left_submit_button.pressed.connect(_close)
	_center_submit_button.pressed.connect(_close)

func _show_dialog(message: String, button_text: String, centered: bool) -> void:
	_hide_dialogs()

	if centered:
		_set_dialog_content(_center_hint_label, _center_submit_button, message, button_text)
		_center_dialog.show()
	else:
		_set_dialog_content(_bottom_left_hint_label, _bottom_left_submit_button, message, button_text)
		_bottom_left_dialog.show()

	show()

func _show_start_round(message: String = "Press 'Continue' to start next round", centered: bool = false) -> void:
	_mode = DialogMode.START_ROUND
	_show_dialog(message, "Continue", centered)

func _show_complete_tutorial() -> void:
	_mode = DialogMode.COMPLETE_TUTORIAL
	_show_dialog("Tutorial complete. Press 'Start Real Game' to start a new game", "Start Real Game", true)

func _on_round_ended() -> void:
	if State.is_tutorial_round:
		_show_complete_tutorial()
	else:
		_show_start_round()

func _close() -> void:
	hide()

	if _mode == DialogMode.COMPLETE_TUTORIAL:
		State.start_real_game()
		Events.game_started.emit()

	Events.starting_round.emit()

func _ready() -> void:
	Events.round_ended.connect(_on_round_ended)
	_connect_submit_buttons()
	hide()
