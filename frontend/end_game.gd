extends Node

@onready var _postgame_survey_dialog: Control = %PostgameSurveyDialog
@onready var _winner_dialog: Control = %WinnerDialog
@onready var _survey_button: Button = %SurveyButton
@onready var _fade_in_animation: AnimationPlayer = %FadeInAnimation

func _ready() -> void:
	_postgame_survey_dialog.hide()
	_survey_button.visible = Bootstrap.forms_enabled
	_survey_button.disabled = Bootstrap.forms_enabled

	if State.winner_id != -1:
		var player = State.players[State.winner_id]
		%Avatar.texture = AvatarLoader.get_player_avatar(player.id)
		%Winner.text = "%s won with %d gold!" % [AvatarLoader.get_player_name(player.id), player.gold]

	_survey_button.pressed.connect(_on_survey_button_pressed)
	_postgame_survey_dialog.submitted.connect(_on_postgame_survey_submitted)
	_fade_in_animation.play("fade_in")
	await _fade_in_animation.animation_finished
	_survey_button.disabled = false

func _on_survey_button_pressed() -> void:
	if not Bootstrap.forms_enabled:
		return

	_survey_button.disabled = true
	_winner_dialog.hide()
	_postgame_survey_dialog.show()

func _on_postgame_survey_submitted(data: Dictionary) -> void:
	await ApiService._async_submit_form("postgame", data)
	_postgame_survey_dialog.hide()
	_redirect_to_postgame_site()

func _redirect_to_postgame_site() -> void:
	if Bootstrap.postgame_redirect_url == "":
		return
	if not Engine.has_singleton("JavaScriptBridge"):
		prints("postgame_redirect_url", Bootstrap.postgame_redirect_url)
		return

	var redirect_url = JSON.stringify(Bootstrap.postgame_redirect_url)
	var javascript_bridge = Engine.get_singleton("JavaScriptBridge")
	javascript_bridge.eval("window.location.assign(%s)" % redirect_url)
