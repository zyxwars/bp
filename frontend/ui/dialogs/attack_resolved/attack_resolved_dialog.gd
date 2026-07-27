extends Control

const GOLD_ICON := "[img width=18 height=18 color=#000000]res://assets/icons/gold.svg[/img]"

@onready var _dialog: Dialog = %Dialog
@onready var _title: Label = %Title
@onready var _label: RichTextLabel = %Label
@onready var _attackers: Control = %Attackers
@onready var _defenders: Control = %Defenders
@onready var _neutral_separator: Control = %NeutralSeparator
@onready var _neutral_players: Control = %NeutralPlayers
@onready var _submit_button: Button = %SubmitButton

var _player_attack_info_scene := preload("res://ui/dialogs/attack_resolved/player_attack_info.tscn")
var _player_attack_info_flipped_scene: PackedScene = load("res://ui/dialogs/attack_resolved/player_attack_info_flipped.tscn")

func _open(attacker_id: int, defender_id: int, attackers_won: bool, gold_captured: int, attacker_ships: int, defender_ships: int, attacker_ally_ids: Array[int], defender_ally_ids: Array[int], neutral_player_ids: Array[int], attacker_invited_player_ids: Array[int], defender_invited_player_ids: Array[int]) -> void:
	for child in _attackers.get_children():
		child.queue_free()
	for child in _defenders.get_children():
		child.queue_free()
	for child in _neutral_players.get_children():
		child.queue_free()
	_neutral_separator.hide()
	_neutral_players.hide()

	var attackers: Array[int] = []
	attackers.append(attacker_id)
	attackers.append_array(attacker_ally_ids)

	var defenders: Array[int] = []
	defenders.append(defender_id)
	defenders.append_array(defender_ally_ids)

	for player_id in attackers:
		var info: PlayerAttackInfo = _player_attack_info_scene.instantiate()
		_attackers.add_child(info)
		info.init(player_id)

	for player_id in defenders:
		var info: PlayerAttackInfo = _player_attack_info_flipped_scene.instantiate()
		_defenders.add_child(info)
		info.init(player_id)

	var all_neutral_player_ids := _get_neutral_player_ids(attackers, defenders, neutral_player_ids)
	for player_id in all_neutral_player_ids:
		if not _neutral_players.visible:
			_neutral_separator.show()
			_neutral_players.show()
		var info: PlayerAttackInfo = _player_attack_info_scene.instantiate()
		_neutral_players.add_child(info)
		info.init(player_id, _get_invite_status(player_id, attacker_id, defender_id, attacker_invited_player_ids, defender_invited_player_ids))

	if attackers_won:
		_title.text = "Attackers won"
	else:
		_title.text = "Defenders won"

	var winner_ships := attacker_ships if attackers_won else defender_ships
	var loser_ships := defender_ships if attackers_won else attacker_ships

	_label.parse_bbcode("%d vs %d ships. %d gold %s captured - half of each loser's pile, split equally among winner (remainder goes to main attacker/defender)." % [winner_ships, loser_ships, gold_captured, GOLD_ICON])

	await get_tree().process_frame
	show()

func _get_neutral_player_ids(attackers: Array[int], defenders: Array[int], neutral_player_ids: Array[int]) -> Array[int]:
	var all_neutral_player_ids: Array[int] = []
	for player_id in neutral_player_ids:
		_append_neutral_player_id(all_neutral_player_ids, player_id, attackers, defenders)
	for player in State.players:
		_append_neutral_player_id(all_neutral_player_ids, player.id, attackers, defenders)
	return all_neutral_player_ids

func _append_neutral_player_id(neutral_player_ids: Array[int], player_id: int, attackers: Array[int], defenders: Array[int]) -> void:
	if attackers.has(player_id) or defenders.has(player_id) or neutral_player_ids.has(player_id):
		return
	neutral_player_ids.append(player_id)

func _get_invite_status(player_id: int, attacker_id: int, defender_id: int, attacker_invited_player_ids: Array[int], defender_invited_player_ids: Array[int]) -> String:
	var inviter_names: Array[String] = []
	if attacker_invited_player_ids.has(player_id):
		inviter_names.append(AvatarLoader.get_player_name(attacker_id))
	if defender_invited_player_ids.has(player_id):
		inviter_names.append(AvatarLoader.get_player_name(defender_id))
	if inviter_names.is_empty():
		return "Not invited."
	return "Invited by %s." % ", ".join(inviter_names)

func _close():
	Events.attack_resolved_acknowledged.emit()
	hide()

func _ready() -> void:
	Events.attack_resolved.connect(_open)
	_dialog.closed.connect(_close)
	_submit_button.pressed.connect(_close)
	hide()
