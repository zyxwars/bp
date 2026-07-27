extends Control

signal submitted(data: Dictionary)

const QUESTIONS := [
	{
		"type": "likert",
		"question": "How would you rate the overall experience playing the game?",
		"low_label": "Very poor",
		"high_label": "Very good",
	},
	{
		"type": "group",
		"question": "Rate your impression of other players on these scales:",
		"questions": [
			{
				"type": "likert",
				"question": "Unintelligent / Intelligent",
				"low_label": "Unintelligent",
				"high_label": "Intelligent",
			},
			{
				"type": "likert",
				"question": "Ignorant / Knowledgeable",
				"low_label": "Ignorant",
				"high_label": "Knowledgeable",
			},
			{
				"type": "likert",
				"question": "Incompetent / Competent",
				"low_label": "Incompetent",
				"high_label": "Competent",
			},
			{
				"type": "likert",
				"question": "Irresponsible / Responsible",
				"low_label": "Irresponsible",
				"high_label": "Responsible",
			},
			{
				"type": "likert",
				"question": "Fake / Natural",
				"low_label": "Fake",
				"high_label": "Natural",
			},
			{
				"type": "likert",
				"question": "Machinelike / Humanlike",
				"low_label": "Machinelike",
				"high_label": "Humanlike",
			},
			{
				"type": "likert",
				"question": "Unconscious / Conscious",
				"low_label": "Unconscious",
				"high_label": "Conscious",
			},
			{
				"type": "likert",
				"question": "Artificial / Lifelike",
				"low_label": "Artificial",
				"high_label": "Lifelike",
			},
			{
				"type": "likert",
				"question": "Unfriendly / Friendly",
				"low_label": "Unfriendly",
				"high_label": "Friendly",
			},
			{
				"type": "likert",
				"question": "Unkind / Kind",
				"low_label": "Unkind",
				"high_label": "Kind",
			},
			{
				"type": "likert",
				"question": "Unpleasant / Pleasant",
				"low_label": "Unpleasant",
				"high_label": "Pleasant",
			},
			{
				"type": "likert",
				"question": "Awful / Nice",
				"low_label": "Awful",
				"high_label": "Nice",
			},
		],
	},
	{
		"type": "group",
		"question": "Rate the agreement with these statements about other players:",
		"questions": [
			{
				"type": "likert",
				"question": "Other players seemed engaged",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "Other players were paying attention to what I said",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "I sensed a connection with other players",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "I understood other players' behavior",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "Players interacted socially with me or other players.",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "I felt that the players were able to coordinate with me or other players.",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "I felt that the players were able to make plans.",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "I felt that other players seemed to have memory.",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "Other players and I formed a strategic alliance.",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
			{
				"type": "likert",
				"question": "Other players had no clue of what they were doing.",
				"low_label": "Strongly disagree",
				"high_label": "Strongly agree",
			},
		],
	},
	{
		"type": "likert",
		"question": "How much do you agree/disagree with the following statement: AI chatbots are capable of strategic decision-making.",
		"low_label": "Strongly disagree",
		"high_label": "Strongly agree",
	},
	{
		"type": "open_text",
		"question": "Describe your game strategy and how it changed over time in as much detail as possible.",
	},
	{
		"type": "likert",
		"question": "Would you say other players adapted their strategies over time?",
		"low_label": "Strongly disagree",
		"high_label": "Strongly agree",
	},
	{
		"type": "likert",
		"question": "Did the three other players differ in their strategies?",
		"low_label": "Strongly disagree",
		"high_label": "Strongly agree",
	},
	{
		"type": "open_text",
		"question": "If you observed the other players employ strategies or adapt them over time, describe what those strategies were and how they changed in as much detail as possible.",
	},
	{
		"type": "rank",
		"question": "How would you order players (including you) according to their skill playing this game?",
		"options_source": "players",
		"options": [],
	},
	{
		"type": "open_text",
		"question": "What made you choose this order?",
	},
	{
		"type": "open_text",
		"question": "What differences have you noticed between players?",
	},
	{
		"type": "likert",
		"question": "Do you think the communication/discussion affected other players' strategies?",
		"low_label": "Strongly disagree",
		"high_label": "Strongly agree",
	},
	{
		"type": "likert",
		"question": "Do you think any other players lied or attempted to deceive others in order to win?",
		"low_label": "Strongly disagree",
		"high_label": "Strongly agree",
	},
	{
		"type": "open_text",
		"question": "Did you trust any of the players during the game? If so, which ones and why?",
	},
	{
		"type": "open_text",
		"question": "Was there anything you liked or disliked about the game, if so explain what it was.",
	},
	{
		"type": "open_text",
		"question": "What additional feedback or suggestions would you like to share?",
	},
]

var _form: FormBuilder

func _ready() -> void:
	_form = FormBuilder.new(%Container, _get_questions())
	_form.value_changed.connect(_update_submit_button)
	%SubmitButton.pressed.connect(_on_submit_pressed)
	_update_submit_button()

func _get_questions() -> Array:
	var questions := QUESTIONS.duplicate(true)
	for question_value in questions:
		var question: Dictionary = question_value
		if question.get("options_source", "") == "players":
			question["options"] = _get_player_rank_options()
	return questions

func _get_player_rank_options() -> Array:
	var options := []
	for player in State.players:
		options.append({
			"label": AvatarLoader.get_player_name(player.id),
			"icon": AvatarLoader.get_player_avatar(player.id),
		})
	return options

func _update_submit_button() -> void:
	var is_complete := _form.is_complete()
	%SubmitButton.disabled = not is_complete
	if is_complete:
		%SubmitButton.text = "Submit"
	else:
		%SubmitButton.text = "Answer all questions to submit (%d/%d)" % [
			_form.get_answered_question_count(),
			_form.get_required_question_count(),
		]

func _on_submit_pressed() -> void:
	if not _form.is_complete():
		return

	var data := _form.get_data()
	submitted.emit(data)
	print("Postgame survey submitted: %s" % JSON.stringify(data))
	hide()
