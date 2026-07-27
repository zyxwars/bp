extends Control

signal value_changed()

@export var label_text: String = ""

@onready var _label: Label = %Label
@onready var _text_edit: TextEdit = %TextEdit

func _ready() -> void:
	_label.text = label_text
	_text_edit.text_changed.connect(_on_text_changed)

func get_value() -> String:
	return _text_edit.text

func _on_text_changed() -> void:
	value_changed.emit()
