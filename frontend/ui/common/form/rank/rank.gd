extends VBoxContainer

signal value_changed()

@export var label_text: String = ""
@export var options: Array = []

var item_scene := preload("res://ui/common/form/rank/rank_item.tscn")
var form_theme := preload("res://ui/common/theme.tres")

@onready var _label: Label = %Label
@onready var _container: VBoxContainer = %VBoxContainer

func _ready() -> void:
	_label.text = label_text
	for i in options.size():
		var item: RankItem = item_scene.instantiate()
		item.option_index = i
		item.theme = form_theme
		_container.add_child(item)
		
		var label: Label = item.get_node("%Label")
		label.text = _get_option_label(options[i])

		var avatar: TextureRect = item.get_node("%Avatar")
		avatar.texture = _get_option_icon(options[i])
		avatar.visible = avatar.texture != null

		item.order_changed.connect(value_changed.emit)

func get_value() -> Array:
	var value := []
	for child in _container.get_children():
		var item: RankItem = child
		value.append(item.option_index)
	return value

func _get_option_label(option: Variant) -> String:
	if option is Dictionary:
		return str(option.get("label", ""))
	return str(option)

func _get_option_icon(option: Variant) -> Texture2D:
	if option is Dictionary:
		var icon: Texture2D = option.get("icon", null)
		return icon
	return null
