extends Control

const GOLD_ICON := "[img width=18 height=18 color=#000000]res://assets/icons/gold.svg[/img]"

@onready var _dialog: Dialog = %Dialog
@onready var _title_label: Label = $Dialog/Control/Title/MarginContainer/HBoxContainer/Title
@onready var _hint_label: RichTextLabel = %HintLabel
@onready var _submit_button: Button = %SubmitButton

var _is_open := false


func _ready() -> void:
	Events.tutorial_phase_started.connect(_open)
	_submit_button.pressed.connect(_close)
	_dialog.closed.connect(_close)
	hide()


func _open(phase_id: String, context: Dictionary) -> void:
	if not State.is_tutorial_round:
		Events.tutorial_phase_started_acknowledged.emit()
		return

	var content := _get_content(phase_id, context)
	_title_label.text = content["title"]
	_hint_label.parse_bbcode(content["message"])
	_submit_button.text = content["button"]
	_is_open = true

	await get_tree().process_frame
	show()


func _close() -> void:
	if not _is_open:
		return

	_is_open = false
	hide()
	Events.tutorial_phase_started_acknowledged.emit()


func _get_content(phase_id: String, context: Dictionary) -> Dictionary:
	match phase_id:
		"overview":
			return {
				"title": "Game Overview",
				"message": "Be the first player to reach 20 gold %s. Use strategy and diplomacy to outplay other players.\nOnly one player can win. If multiple players reach 20+ gold %s simultaneously, the player with the most gold %s wins. Another round is played if the gold %s is tied.\n\nEach round players split ships between exploration and combat.\n- Exploring ships each bring back 1 gold %s at the end of the round (guaranteed income).\n- Ships kept at home are used for combat.\n- Splitting ships is a tradeoff between guaranteed income and combat strength." % [GOLD_ICON, GOLD_ICON, GOLD_ICON, GOLD_ICON, GOLD_ICON],
				"button": "Continue",
			}
		"exploration":
			return {
				"title": "Exploration Phase",
				"message": "All players secretly choose how many ships to send exploring. Players do not know each other's ship allocation. You'll be messaging with the other players throughout the game. Use the messages to your advantage to try to win.",
				"button": "Start Exploration",
			}
		"attacker":
			var attacker_phase_id := int(context.get("attacker_id", -1))
			var attacker_intro := "%s is the attacker." % AvatarLoader.get_player_name(attacker_phase_id)
			if attacker_phase_id == State.get_this_player().id:
				attacker_intro = "You are the attacker."
			return {
				"title": "Attacker Decision",
				"message": "%s The attacker chooses one defender and may invite allies to help. Only ships kept at home can fight, so exploration choices matter now." % attacker_intro,
				"button": "Continue",
			}
		"defender":
			var defender_phase_attacker_id := int(context.get("attacker_id", -1))
			var defender_phase_defender_id := int(context.get("defender_id", -1))
			var defender_intro := "%s chose %s as the defender." % [AvatarLoader.get_player_name(defender_phase_attacker_id), AvatarLoader.get_player_name(defender_phase_defender_id)]
			if defender_phase_defender_id == State.get_this_player().id:
				defender_intro = "You were chosen as the defender."
			return {
				"title": "Defense Decision",
				"message": "%s The defender can invite allies to help resist the attack. Invitations are public and invited players can decide which side to join." % defender_intro,
				"button": "Continue",
			}
		"allies":
			return {
				"title": "Choose Sides",
				"message": "Invited players now choose a side. They can support the attacker, support the defender or stay neutral. The side with more total home ships wins.",
				"button": "Continue",
			}
		_:
			return {
				"title": "",
				"message": "",
				"button": "Continue",
			}
