extends TagItTool


@onready var original_txt_edt: TextEdit = $VBoxContainer/OriginalTxtEdt
@onready var separator_ln_edt: LineEdit = $VBoxContainer/ConfigContainer/SeparatorLnEdt
@onready var character_spn: SpinBox = $VBoxContainer/ConfigContainer/CharacterSpn
@onready var resize_btn: Button = $VBoxContainer/ResizeBtn
@onready var result_txt_edit: TextEdit = $VBoxContainer2/ResultTxtEdit
@onready var copy_btn: Button = $VBoxContainer2/CopyBtn


func _init() -> void:
	tool_id = "list_clamper"
	tool_description = "Limit the text length of your tag list."
	requires_save = false


func _ready() -> void:
	resize_btn.pressed.connect(_on_resize_btn_pressed)
	copy_btn.pressed.connect(_on_copy_result_pressed)


func _on_resize_btn_pressed() -> void:
	var character_limit: int = int(character_spn.value)
	
	if character_limit <= 0:
		result_txt_edit.text = ""
		return
	
	var separator: String = separator_ln_edt.text.c_unescape()
	var tag_text: String = original_txt_edt.text
	var split_tags: PackedStringArray = tag_text.split(separator)
	
	var tags: Dictionary[String, bool] = {}
	var tags_in_order: Array[String] = []
	
	for tag in split_tags:
		var clean_tag: String = tag.strip_edges().to_lower()
		if clean_tag.is_empty() or tags.has(clean_tag):
			continue
		tags[clean_tag] = true
		tags_in_order.append(clean_tag)
	
	var tags_in_range: PackedStringArray = []
	var total_len: int = 0
	var sep_len: int = separator.length()
	for tag in tags_in_order:
		var new_len: int = total_len + tag.length()
		if not tags_in_range.is_empty():
			new_len += sep_len
		if character_limit < new_len:
			break
		tags_in_range.append(tag)
		total_len = new_len
	
	result_txt_edit.text = separator.join(tags_in_range)


func _on_copy_result_pressed() -> void:
	DisplayServer.clipboard_set(result_txt_edit.text)
