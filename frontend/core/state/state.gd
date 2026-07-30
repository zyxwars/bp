## Global game state
extends Node

enum AttackSide {
	Attack,
	Defense,
	Neutral,
}

# NOTE: KEEP IN SYNC WITH BACKEND PROMPTS
const SHIP_COUNT = 5;
const STARTING_GOLD = 3;
const WIN_GOLD = 20;
const MAX_MEMORY_SIZE = 30


var players: Array[PlayerState]
var game_round: int
var winner_id: int

var session_id: String
var user_id: String
var is_tutorial_round := false

func _ready() -> void:
	load_state()

func load_state() -> void:
	session_id = Time.get_datetime_string_from_system(true)
	user_id = _load_user_id_from_query()
	if user_id == "":
		push_warning("Missing PROLIFIC_PID query parameter; user_id will be empty.")

	reset_play_state()

	prints(user_id, session_id)

func start_tutorial_round() -> void:
	is_tutorial_round = true
	reset_play_state()

func start_real_game() -> void:
	is_tutorial_round = false
	reset_play_state()

func reset_play_state() -> void:
	while players.size() < 4:
		var player_id := players.size()
		players.push_back(PlayerState.new(player_id, "agent%d" % player_id))

	while players.size() > 4:
		players.pop_back()

	for i in range(players.size()):
		var player := players[i]
		player.id = i
		player.gold = STARTING_GOLD
		player.exploration_ship_count = 0
		player.attack_gold_change = 0
		player.agent_state = _new_agent_state(i)

	get_this_player().agent_state = null

	game_round = 1
	winner_id = -1

func _new_agent_state(player_id: int) -> Dictionary:
	return {
		"model": "agent%d" % player_id,
		"history": [],
		"strategy": "",
		"playerAnalysis": {},
	}

func _load_user_id_from_query() -> String:
	if not Engine.has_singleton("JavaScriptBridge"):
		return ""

	var javascript_bridge = Engine.get_singleton("JavaScriptBridge")
	var prolific_pid = javascript_bridge.eval("(() => { const params = new URLSearchParams(window.location.search); return params.get('PROLIFIC_PID') || ''; })()")
	return str(prolific_pid)


func get_this_player() -> PlayerState:
	return players[0]
