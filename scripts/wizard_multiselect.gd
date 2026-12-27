class_name WizardMultiSelectPopupMenu
extends PopupMenu

signal item_toggled(idx: int)


func connect_signals() -> void:
	index_pressed.connect(_on_index_pressed)


func _on_index_pressed(idx: int) -> void:
	if is_item_checkable(idx):
		var to: bool = not is_item_checked(idx)
		set_item_checked(idx, to)
		item_toggled.emit(idx, to)
