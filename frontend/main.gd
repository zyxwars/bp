extends Node

var end_game_scene := preload("res://end_game.tscn")

@onready var _start_game_dialog: Control = %StartGameDialog
@onready var _pregame_survey_dialog: Control = %PregameSurveyDialog
@onready var _fade_out_animation: AnimationPlayer = %FadeOutAnimation

var _is_changing_to_end_game := false

func _ready() -> void:
	Events.player_won.connect(_on_player_won)
	_pregame_survey_dialog.submitted.connect(_on_pregame_survey_submitted)

	if Bootstrap.forms_enabled:
		_start_game_dialog.hide()
		_pregame_survey_dialog.show()
	else:
		_pregame_survey_dialog.hide()
		_start_game_dialog.show()
	
func _on_player_won(_player_id):
	if _is_changing_to_end_game:
		return

	_is_changing_to_end_game = true
	_fade_out_animation.play("fade_out")
	await _fade_out_animation.animation_finished
	get_tree().change_scene_to_packed(end_game_scene)

func _on_pregame_survey_submitted(data: Dictionary) -> void:
	await ApiService._async_submit_form("pregame", data)
	_start_game_dialog.show()
