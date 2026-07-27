extends Control

signal submitted(data: Dictionary)

const QUESTIONS := [
	{
		"type": "single_choice",
		"question": "What is your age?",
		"options": [
			"Under 18",
			"18-24",
			"25-34",
			"35-44",
			"45-54",
			"55-64",
			"65 and above",
		],
	},
	{
		"type": "single_choice",
		"question": "Which gender do you identify as?",
		"options": [
			"Man",
			"Woman",
			"Nonbinary",
		],
	},
	{
		"type": "single_choice",
		"question": "What is the highest education level you have completed?",
		"options": [
			"None completed",
			"Primary education",
			"Secondary education",
			"High school diploma",
			"Technical/community college",
			"Undergraduate degree",
			"Graduate degree",
			"Doctoral degree",
		],
	},
	{
		"type": "single_choice",
		"question": "How often do you play computer games or board games?",
		"options": [
			"At least once a week",
			"At least once a month",
			"A few times per year",
			"Less than once per year",
			"Never",
		],
	},
	{
		"type": "single_choice",
		"question": "How often do you play multiplayer social deduction or negotiation games (such as Diplomacy, Among Us, Secret Hitler, Werewolf, or similar games that involve persuasion, deception, bluffing, or negotiation)?",
		"options": [
			"At least once a week",
			"At least once a month",
			"A few times per year",
			"Less than once per year",
			"Never",
		],
	},
	{
		"type": "open_text",
		"question": "Name any social deduction, bluffing, or negotiation games you have played previously (e.g. Diplomacy, Among Us, Secret Hitler, Werewolf)?",
	},
	{
		"type": "single_choice",
		"question": "How often do you use AI chatbots, such as ChatGPT?",
		"options": [
			"Multiple times a day",
			"Daily",
			"Weekly",
			"Monthly",
			"Rarely",
			"Never",
		],
	},
	{
		"type": "open_text",
		"question": "What do you use these AI chatbots for?",
	},
	{
		"type": "likert",
		"question": "What is your general attitude towards these AI chatbots?",
		"low_label": "Very negative",
		"high_label": "Very positive",
	},
	{
		"type": "open_text",
		"question": "What are your thoughts on the idea of chatbots incorporated as AI opponents in multiplayer games? Explain.",
	},
	{
		"type": "likert",
		"question": "How much do you agree/disagree with the following statement: AI chatbots are capable of strategic decision-making.",
		"low_label": "Strongly disagree",
		"high_label": "Strongly agree",
	},
]

var _form: FormBuilder

func _ready() -> void:
	_form = FormBuilder.new(%Container, QUESTIONS)
	_form.value_changed.connect(_update_submit_button)
	%SubmitButton.pressed.connect(_on_submit_pressed)
	_update_submit_button()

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
	hide()
