class_name WizardClothingTree
extends Tree


var _clothing: Dictionary[String, Dictionary] = {}
var root_visible: bool = true:
	set(v):
		root_visible = v
		if is_node_ready():
			get_root().collapsed = not v


func _init() -> void:
	column_titles_visible = true
	hide_root = true
	custom_minimum_size.y = 260
	theme = preload("res://style/table_theme.tres")
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	
	set_column_title(0, "Apparel Item")
	
	add_theme_constant_override(&"h_separation", 16)
	add_theme_constant_override(&"draw_relationship_lines", 1)
	add_theme_constant_override(&"relationship_line_width", 3)
	add_theme_constant_override(&"parent_hl_line_width", 3)
	add_theme_constant_override(&"children_hl_line_width", 3)
	add_theme_stylebox_override(&"focus", preload("res://style/clothing_tree_style_focus.tres"))


func _ready() -> void:
	_clothing = WizardBodyData.get_clothing_entries()
	var clothing_keys: Array = _clothing.keys()
	clothing_keys.sort_custom(_sort_custom_main_keys)
	
	var root: TreeItem = create_item()
	root.collapsed = not root_visible
	
	for key in clothing_keys:
		var data: Dictionary = _clothing[key]
		var display: String = DictUtils.get_string_value(data, "display", "[DISPLAY MISSING]")
		var tooltip: String = DictUtils.get_string_value(data, "tooltip", "")
		
		var cloth_cat: TreeItem = root.create_child()
		cloth_cat.set_cell_mode(0, TreeItem.CELL_MODE_CHECK)
		cloth_cat.set_editable(0, true)
		cloth_cat.collapsed = true
		cloth_cat.disable_folding = true
		cloth_cat.set_text(0, display)
		cloth_cat.set_metadata(0, key)
		if not tooltip.is_empty():
			cloth_cat.set_tooltip_text(0, tooltip)
		
		var sub_items: Dictionary = data.get("entries", DictUtils.EMPTY)
		if sub_items.is_empty():
			continue
		
		var sub_keys: Array = sub_items.keys()
		sub_keys.sort_custom(
			func(a:String,b:String) -> bool:
				var d_a: String = DictUtils.get_string_value(sub_items[a], "display", "[DISPLAY MISSING]")
				var d_b: String = DictUtils.get_string_value(sub_items[b], "display", "[DISPLAY MISSING]")
				return d_a < d_b)
		
		for sub_clothing in sub_keys:
			var s_data: Dictionary = sub_items[sub_clothing]
			var s_display: String = DictUtils.get_string_value(
					s_data,
					"display",
					"[DISPLAY MISSING]")
			var s_tooltip: String = DictUtils.get_string_value(
					s_data,
					"tooltip")
			
			var new_sub: TreeItem = cloth_cat.create_child()
			new_sub.set_cell_mode(0, TreeItem.CELL_MODE_CHECK)
			new_sub.set_editable(0, true)
			new_sub.set_text(0, s_display)
			new_sub.set_metadata(0, sub_clothing)
			if not s_tooltip.is_empty():
				new_sub.set_tooltip_text(0, s_tooltip)
	
	item_edited.connect(_on_item_edited)


func get_state() -> Dictionary[String, Dictionary]:
	var items: Dictionary[String, Dictionary] = {}
	
	for item in get_root().get_children():
		if not item.is_checked(0):
			continue
		
		var c_id: String = item.get_metadata(0)
		var target: Dictionary[String, bool] = {}
		for subitem in item.get_children():
			if not subitem.is_checked(0):
				continue
			var sub_id: String = subitem.get_metadata(0)
			target[sub_id] = true
		items[c_id] = target
	
	return items


func set_state(state: Dictionary) -> void:
	for item in get_root().get_children():
		var c_id: String = item.get_metadata(0)
		if not state.has(c_id):
			item.set_checked(0, false)
			item.collapsed = true
			item.disable_folding = true
			continue
		
		item.set_checked(0, true)
		item.collapsed = false
		item.disable_folding = false
		
		var data: Dictionary = state[c_id]
		for sub_item in item.get_children():
			var sub_key: String = sub_item.get_metadata(0)
			sub_item.set_checked(
					0,
					data.get(sub_key, false))


func reset_state() -> void:
	var root: TreeItem = get_root()
	root.call_recursive(&"set_checked", 0, false)
	for item in get_root().get_children():
		item.collapsed = true
		item.disable_folding = true


func get_clothing_tags() -> Array[String]:
	var tags: Array[String] = []
	var added_categories: Dictionary[String, Array] = {}
	
	var checked_cats: Array[String] = []
	for t_item: TreeItem in get_root().get_children():
		if t_item.is_checked(0):
			checked_cats.append(t_item.get_metadata(0))
	
	var is_single_category: bool = checked_cats.size() == 1
	
	for t_item: TreeItem in get_root().get_children():
		if not t_item.is_checked(0):
			continue
		
		var c_key: String = t_item.get_metadata(0)
		var c_data: Dictionary = _clothing[c_key]
		var tag: String = DictUtils.get_string_value(c_data, "tag")
		var cat_only_tag: String = c_data.get("only_tag", "")
		var is_unique: bool = true
		
		if not added_categories.has(c_key):
			added_categories[c_key] = Arrays.create_typed(TYPE_STRING)
		
		for c_entry: TreeItem in t_item.get_children():
			if not c_entry.is_checked(0):
				continue
			
			var entry_key: String = c_entry.get_metadata(0)
			var s_tag: String = DictUtils.get_string_value(
					c_data["entries"][entry_key],
					"tag")
			if not s_tag.is_empty():
				tags.append(s_tag)
				added_categories[c_key].append(entry_key)
				is_unique = false
		
		var checked_entries: Array = added_categories[c_key]
		var resolved_only_tag: String = ""
		
		if is_single_category:
			if checked_entries.size() == 1:
				var entry_data: Dictionary = c_data["entries"][checked_entries[0]]
				resolved_only_tag = entry_data.get("only_tag", cat_only_tag)
			else:
				resolved_only_tag = cat_only_tag
			
			if not resolved_only_tag.is_empty():
				tags.append(resolved_only_tag)
		
		var mode: int = c_data.get("include_standalone", WizardBodyData.StandaloneMode.NEVER)
		if mode == WizardBodyData.StandaloneMode.ALWAYS:
			if not tag.is_empty():
				tags.append(tag)
		elif mode == WizardBodyData.StandaloneMode.ONLY_UNIQUE:
			if not tag.is_empty() and is_unique and resolved_only_tag.is_empty():
				tags.append(tag)
	
	return tags


func _on_item_edited() -> void:
	var item: TreeItem = get_edited()
	var checked: bool = item.is_checked(0)
	item.disable_folding = not checked
	item.collapsed = not checked


func _sort_custom_main_keys(a: String, b: String) -> bool:
	var a_display: String = DictUtils.get_string_value(
			_clothing[a],
			"display",
			"[DISPLAY MISSING]")
	var b_display: String = DictUtils.get_string_value(
			_clothing[b],
			"display",
			"[DISPLAY MISSING]")
	return a_display < b_display
