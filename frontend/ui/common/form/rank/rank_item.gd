class_name RankItem extends PanelContainer

signal order_changed()

var option_index := -1
var drag_preview: Control

func _process(_delta: float) -> void:
	if is_instance_valid(drag_preview):
		drag_preview.global_position.x = global_position.x

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview = duplicate()
	preview.custom_minimum_size = size
	preview.size = size
	var control = Control.new()
	control.add_child(preview)
	preview.position = - size / 2.0
	set_drag_preview(control)
	modulate.a = 0.0
	
	drag_preview = preview
	
	return self

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate.a = 1.0

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if data is RankItem and data != self:
		var parent = get_parent()
		var my_idx = get_index()
		if at_position.y > size.y / 2:
			my_idx += 1
		var data_idx = data.get_index()
		if data_idx < my_idx:
			my_idx -= 1
		parent.move_child(data, my_idx)
		order_changed.emit()
		return true
	return data is RankItem
