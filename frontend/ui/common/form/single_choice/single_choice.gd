extends VBoxContainer

signal value_changed()

@export var label_text: String = ""
@export var options: Array = []

var item_scene := preload("res://ui/common/form/single_choice/single_choice_item.tscn")
var form_theme := preload("res://ui/common/theme.tres")
var _button_group := ButtonGroup.new()

@onready var _label: Label = %Label
@onready var _container: Container = %Container

func _ready() -> void:
	theme = form_theme
	_label.text = label_text
	for i in options.size():
		var checkbox: CheckBox = item_scene.instantiate()
		checkbox.theme = form_theme
		checkbox.text = str(options[i])
		checkbox.button_group = _button_group
		checkbox.set_meta("value", i)
		checkbox.toggled.connect(_on_option_toggled)
		_container.add_child(checkbox)

func get_value() -> int:
	var pressed = _button_group.get_pressed_button()
	if pressed:
		return pressed.get_meta("value")
	return -1

func _on_option_toggled(pressed: bool) -> void:
	if pressed:
		value_changed.emit()
