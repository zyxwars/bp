extends Control

signal value_changed()

@export var label_text: String = ""
@export var low_label_text: String = ""
@export var high_label_text: String = ""
@export var steps: int = 7

var step_scene := preload("res://ui/common/form/likert/likert_step.tscn")
var form_theme := preload("res://ui/common/theme.tres")

var _button_group := ButtonGroup.new()

@onready var _label: Label = %Label
@onready var _low_label: Label = %Label1
@onready var _high_label: Label = %Label2
@onready var _container := %HBoxContainer

func _ready() -> void:
	_label.text = label_text
	_low_label.text = low_label_text
	_high_label.text = high_label_text
	for child in _container.get_children():
		child.queue_free()
	
	for i in steps:
		var step = step_scene.instantiate()
		step.theme = form_theme
		_container.add_child(step)
		
		var step_label: Label = step.get_node("%Label")
		step_label.text = str(i + 1)
		
		var checkbox: CheckBox = step.get_node("%CheckBox")
		checkbox.theme = form_theme
		checkbox.button_group = _button_group
		checkbox.set_meta("value", i + 1)
		checkbox.toggled.connect(_on_step_toggled)

func get_value() -> int:
	var pressed = _button_group.get_pressed_button()
	if pressed:
		return pressed.get_meta("value")
	return -1

func _on_step_toggled(pressed: bool) -> void:
	if pressed:
		value_changed.emit()
