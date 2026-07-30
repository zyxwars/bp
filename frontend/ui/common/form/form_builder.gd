class_name FormBuilder
extends RefCounted

signal value_changed()

const OPEN_TEXT_SCENE := preload("res://ui/common/form/open_text/open_text.tscn")
const SINGLE_CHOICE_SCENE := preload("res://ui/common/form/single_choice/single_choice.tscn")
const LIKERT_SCALE_SCENE := preload("res://ui/common/form/likert/likert_scale.tscn")
const RANK_SCENE := preload("res://ui/common/form/rank/rank.tscn")

const GROUP_SPACING := 16

var _questions: Array
var _controls: Array[Control] = []

func _init(container: Container, questions: Array) -> void:
	_questions = questions
	for question in _questions:
		var control = create_control(question)
		container.add_child(control)
		_controls.append(control)
		_connect_value_changed(question, control)

func is_complete() -> bool:
	if _questions.size() != _controls.size():
		return false

	for i in _questions.size():
		var question: Dictionary = _questions[i]
		if question["type"] == "label-group":
			continue
		if not _has_answer(question, _controls[i]):
			return false
	return true

func get_answered_question_count() -> int:
	var count := 0
	for i in min(_questions.size(), _controls.size()):
		var question: Dictionary = _questions[i]
		count += _get_answered_question_count(question, _controls[i])
	return count

func get_required_question_count() -> int:
	var count := 0
	for question_value in _questions:
		var question: Dictionary = question_value
		count += _get_required_question_count(question)
	return count

func get_data() -> Dictionary:
	var data := {}
	for i in _questions.size():
		var question: Dictionary = _questions[i]
		if question["type"] == "label-group":
			continue

		_add_data(question, _controls[i], data)
	return data

func create_control(question: Dictionary) -> Control:
	match question["type"]:
		"single_choice":
			var single_choice = SINGLE_CHOICE_SCENE.instantiate()
			single_choice.label_text = question["question"]
			single_choice.options = question["options"]
			return single_choice
		"open_text":
			var open_text = OPEN_TEXT_SCENE.instantiate()
			open_text.label_text = question["question"]
			return open_text
		"rank":
			var rank = RANK_SCENE.instantiate()
			rank.label_text = question["question"]
			rank.options = question["options"]
			return rank
		"likert":
			var likert_scale = LIKERT_SCALE_SCENE.instantiate()
			likert_scale.label_text = question["question"]
			likert_scale.low_label_text = question["low_label"]
			likert_scale.high_label_text = question["high_label"]
			likert_scale.steps = 7
			return likert_scale
		"group":
			var group = VBoxContainer.new()
			group.add_theme_constant_override("separation", GROUP_SPACING)

			var label = Label.new()
			label.text = question["question"]
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			group.add_child(label)

			var question_container = VBoxContainer.new()
			question_container.add_theme_constant_override("separation", GROUP_SPACING)
			group.add_child(question_container)

			var question_controls: Array[Control] = []
			for child_question_value in question["questions"]:
				var child_question: Dictionary = child_question_value
				var child_control = create_control(child_question)
				question_container.add_child(child_control)
				question_controls.append(child_control)

			group.set_meta("question_controls", question_controls)
			return group
		"label-group":
			var label = Label.new()
			label.text = question["question"]
			return label

	push_error("Unsupported question type: %s" % question["type"])
	return Control.new()

func _connect_value_changed(question: Dictionary, control: Control) -> void:
	match question["type"]:
		"single_choice", "open_text", "likert", "rank":
			control.connect("value_changed", value_changed.emit)
		"group":
			var question_controls := _get_group_controls(control)
			for i in question["questions"].size():
				var child_question: Dictionary = question["questions"][i]
				_connect_value_changed(child_question, question_controls[i])

func _add_data(question: Dictionary, control: Control, data: Dictionary) -> void:
	if question["type"] == "group":
		var question_controls := _get_group_controls(control)
		for i in question["questions"].size():
			var child_question: Dictionary = question["questions"][i]
			_add_data(child_question, question_controls[i], data)
		return

	data[question["question"]] = _get_data_value(question, control)

func _get_data_value(question: Dictionary, control: Control) -> Variant:
	var value = control.get_value()
	match question["type"]:
		"single_choice":
			return _get_option_label(question["options"][value])
		"rank":
			var ranked_options: Array[String] = []
			for option_index in value:
				ranked_options.append(_get_option_label(question["options"][option_index]))
			return ranked_options
	return value

func _get_option_label(option: Variant) -> String:
	if option is Dictionary:
		return str(option.get("label", ""))
	return str(option)

func _get_group_controls(group: Control) -> Array:
	if not group.has_meta("question_controls"):
		return []

	return group.get_meta("question_controls")

func _has_answer(question: Dictionary, control: Control) -> bool:
	if question["type"] == "group":
		var question_controls := _get_group_controls(control)
		if question["questions"].size() != question_controls.size():
			return false

		for i in question["questions"].size():
			var child_question: Dictionary = question["questions"][i]
			if not _has_answer(child_question, question_controls[i]):
				return false
		return true

	var value = control.get_value()
	match question["type"]:
		"single_choice", "likert":
			return value != -1
		"open_text":
			return str(value).strip_edges() != ""
		"rank":
			return value is Array and value.size() == question["options"].size()

	return false

func _get_answered_question_count(question: Dictionary, control: Control) -> int:
	if question["type"] == "label-group":
		return 0

	if question["type"] == "group":
		var count := 0
		var question_controls := _get_group_controls(control)
		for i in min(question["questions"].size(), question_controls.size()):
			var child_question: Dictionary = question["questions"][i]
			count += _get_answered_question_count(child_question, question_controls[i])
		return count

	return 1 if _has_answer(question, control) else 0

func _get_required_question_count(question: Dictionary) -> int:
	if question["type"] == "label-group":
		return 0

	if question["type"] == "group":
		var count := 0
		for child_question_value in question["questions"]:
			var child_question: Dictionary = child_question_value
			count += _get_required_question_count(child_question)
		return count

	return 1
