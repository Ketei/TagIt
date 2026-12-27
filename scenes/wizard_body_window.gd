class_name WizardBodyPropertiesGUI
extends VBoxContainer


var _field_pool: Dictionary[String, WizardPropertyEntry] = {}

@export var min_similarity: float = 0.55

var menu_enabled: bool = false:
	set(e):
		menu_enabled = e
		if add_field_mn != null:
			add_field_mn.disabled = not e
		if field_auto_fill != null:
			field_auto_fill.editable = e
var added_fields: Dictionary[String, Control] = {}
var submenus: Dictionary[String, PopupMenu] = {}
var body_entries: Dictionary[String, Dictionary] = {}

@onready var properties_fields: VBoxContainer = $SmoothScrollContainer/PropertiesFields
@onready var add_field_mn: MenuButton = $MainMenuContainer/AddFieldMn
@onready var field_auto_fill: AutoFillLineEdit = $MainMenuContainer/FieldAutoFill


func _ready() -> void:
	add_field_mn.disabled = not menu_enabled
	field_auto_fill.editable = menu_enabled
	
	var menu_popup: PopupMenu = add_field_mn.get_popup()
	var submenu_items: Dictionary[String, Array] = {}
	body_entries = WizardBodyData.get_body_entries()
	
	menu_popup.max_size.y = 300
	
	for key in body_entries:
		if typeof(key) != TYPE_STRING or typeof(body_entries[key]) != TYPE_DICTIONARY:
			continue
		if body_entries[key].is_empty():
			continue
		
		var data: Dictionary = body_entries[key]
		var submenu_str: String = DictUtils.get_string_value(data, "menu")
		if submenu_str.is_empty():
			continue
		
		if not submenu_items.has(submenu_str):
			submenu_items[submenu_str] = Arrays.create_typed(TYPE_STRING)
		submenu_items[submenu_str].append(key)
	
	var keys: Array = submenu_items.keys()
	keys.sort()
	
	for submenu_str: String in keys:
		var arr: Array = submenu_items[submenu_str]
		if arr.is_empty():
			continue
		
		arr.sort_custom(
				func(a: String, b: String) -> bool:
					var a_data: Dictionary = body_entries.get(a, DictUtils.EMPTY)
					var b_data: Dictionary = body_entries.get(b, DictUtils.EMPTY)
					var a_name: String = DictUtils.get_string_value(
							a_data,
							"display",
							"[MISSING DISPLAY]")
					var b_name: String = DictUtils.get_string_value(
							b_data,
							"display",
							"[MISSING DISPLAY]")
					return a_name.naturalnocasecmp_to(b_name) < 0)
		
		var pop: PopupMenu = PopupMenu.new()
		pop.max_size.y = 300
		for item in arr:
			pop.add_item(body_entries[item].get("display", "[MISSING DISPLAY]"))
			pop.set_item_metadata(-1, item)
			submenus[item] = pop
		
		menu_popup.add_submenu_node_item(submenu_str, pop)
		pop.index_pressed.connect(_on_add_field_pressed.bind(pop))
	
	field_auto_fill.text_submitted.connect(_on_field_submitted)
	field_auto_fill.timer_finished.connect(_on_debounce_timer_finished)


func _on_field_submitted(text: String) -> void:
	field_auto_fill.text = ""
	if not body_entries.has(text) or added_fields.has(text):
		return
	
	var sub: PopupMenu = submenus[text]
	for idx in sub.item_count:
		if sub.get_item_metadata(idx) == text:
			sub.set_item_disabled(idx, true)
			break
	_add_field_internal(text, DictUtils.EMPTY, false)


func _on_debounce_timer_finished() -> void:
	var current_text: String = field_auto_fill.text.strip_edges().to_lower()
	if current_text.is_empty():
		return
	var text_len: int = current_text.length()
	var available_fields: Array = body_entries.keys()
	Arrays.subtract_array(available_fields, added_fields.keys())
	
	var potential_options: Array[Dictionary] = []
	var matches: Array[Dictionary] = [] # {"key": "fur", "score": 0.7584}
	
	for field_id:String in available_fields:
		var display: String = body_entries[field_id].get("display", "")
		
		var field_slice: String = field_id.substr(0, text_len).to_lower()
		var display_slice: String = display.substr(0, text_len).to_lower()
		
		var score: float = Strings.levenshtein_similarity(current_text, field_slice, min_similarity)
		var display_score: float = 0.0 if display_slice.is_empty() else Strings.levenshtein_similarity(
				current_text,
				display_slice,
				min_similarity)
		
		if min_similarity <= score or min_similarity <= display_score:
			matches.append({"key": field_id, "score": maxf(score, display_score), "alias": display, "use_alias": score < display_score})
	
	if not matches.is_empty():
		matches.sort_custom(
			func (a:Dictionary, b:Dictionary) -> bool:
				return b["score"] < a["score"])
		
		potential_options.assign(
				matches.map(
						func(i:Dictionary) -> Variant:
							var display: String = i["alias"] if i["use_alias"] else i["key"]
							var item: Dictionary = {
								"key": i["key"],
								"display": display}
							return item))
	
	if not potential_options.is_empty():
		var alias_array: Array[Dictionary] = []
		for item in potential_options:
			var tag: String = item["key"]
			var display: String = item["display"]
			
			if tag == display:
				alias_array.append({"tag": tag})
			else:
				alias_array.append({"tag": display, "alias": tag})
		
		field_auto_fill.add_items_with_alias(alias_array)
		field_auto_fill.show_items()


func get_tags() -> Array[String]:
	var tags: Array[String] = []
	
	for field_id in added_fields:
		var field_data: Dictionary = body_entries[field_id]
		
		var properties: Dictionary = field_data.get("properties", DictUtils.EMPTY)
		
		var data: Dictionary = added_fields[field_id].get_selected()
		var properties_added: Dictionary[String, Variant] = {}
		var color_properties: Dictionary[String, Array] = {}
		
		for property_id in data:
			if not properties.has(property_id):
				continue
			var property_data: Dictionary = properties[property_id]
			var type: int = property_data.get("mode", -1)
			
			if type == -1:
				continue
			
			match type:
				WizardBodyData.PropertyMode.DROPDOWN:
					var dropdown_tag: String = data[property_id]
					if not dropdown_tag.is_empty():
						properties_added[property_id] = null
						tags.append(dropdown_tag)
				WizardBodyData.PropertyMode.CHECK:
					var is_checked: bool = data[property_id]
					var tag: String = property_data.get("tags", DictUtils.EMPTY).get(is_checked, "")
					if not tag.is_empty():
						properties_added[property_id] = null
						tags.append(tag)
				WizardBodyData.PropertyMode.RANGE:
					var value: int = data[property_id]
					var format_data: Dictionary = property_data.get("format", DictUtils.EMPTY)
					var val_str: String = str(value)
					if format_data.has(val_str):
						var t: String = format_data[val_str]
						if not t.is_empty():
							tags.append(format_data[val_str])
							properties_added[property_id] = null
					elif format_data.has("_"):
						var base_str: String = format_data["_"]
						var for_tag: String = base_str.format({"n": value})
						if not for_tag.is_empty():
							tags.append(for_tag)
							properties_added[property_id] = null
				WizardBodyData.PropertyMode.COLORS:
					color_properties[property_id] = data[property_id]
				WizardBodyData.PropertyMode.MULTI_SELECT:
					var t: Dictionary[String, Variant] = {}
					for tag in data[property_id]:
						if not tag.is_empty():
							t[tag] = null
					if not t.is_empty():
						tags.append_array(t.keys())
						properties_added[property_id] = null
		
		for property_id in color_properties:
			var prop: Dictionary = properties.get(property_id, DictUtils.EMPTY)
			if prop.is_empty():
				continue
			
			var overrides: Dictionary = prop.get("overrides", DictUtils.EMPTY)
			var combine_with: String = prop.get("combine_with", "")
			var combine_if: Dictionary = prop.get("combine_if", DictUtils.EMPTY)
			var combined: bool = false
			
			if data.has(combine_with):
				for cond in combine_if:
					var type: int = typeof(data[combine_with])
					var condition_found: bool = false
					
					if type == TYPE_ARRAY:
						if data[combine_with].has(cond):
							condition_found = true
					elif type == TYPE_STRING:
						if cond == data[combine_with]:
							condition_found = true
					
					if not condition_found:
						continue
					
					var comb_string: String = combine_if[cond]
					for color in color_properties[property_id]:
						var tag: String = comb_string.format({"c": color})
						if not tag.is_empty():
							properties_added[property_id] = null
							tags.append(tag)
					combined = true
					break
			
			if not combined:
				var color_str: String = properties.get(property_id, DictUtils.EMPTY).get("tag", "")
				for color in color_properties[property_id]:
					var add_tag: String = ""
					
					if overrides.has(color):
						add_tag = overrides[color]
					else:
						add_tag = color_str.format({"c": color})
					
					if not add_tag.is_empty():
						tags.append(add_tag)
						properties_added[property_id] = null
		
		var standalone_tag: String = field_data.get("tag", "")
		if not standalone_tag.is_empty():
			var standalone_mode: int = field_data.get(
					"include_standalone",
					WizardBodyData.StandaloneMode.NEVER)
			
			if standalone_mode == WizardBodyData.StandaloneMode.ALWAYS:
				tags.append(standalone_tag)
			elif standalone_mode == WizardBodyData.StandaloneMode.ONLY_UNIQUE:
				var skip_keys: Array = field_data.get("exclude_standalone_when", Arrays.EMPTY)
				if skip_keys.is_empty():
					if properties_added.is_empty():
						tags.append(standalone_tag)
				else:
					var add: bool = true
					for prop in skip_keys:
						if properties_added.has(prop):
							add = false
							break
					if add:
						tags.append(standalone_tag)
	
	return tags


func get_state() -> Dictionary[String, Dictionary]:
	var data: Dictionary[String, Dictionary] = {}
	
	for field_id in added_fields:
		var state: Dictionary = added_fields[field_id].get_selected()
		data[field_id] = state
	
	return data


func clear() -> void:
	for field_id in added_fields.keys():
		_deactivate_field(field_id)


func set_state(state: Dictionary) -> void:
	clear()
	
	for id in state:
		if added_fields.has(id): continue
		if typeof(id) != TYPE_STRING or not body_entries.has(id):
			continue
		
		var saved_props: Variant = state[id]
		if typeof(saved_props) != TYPE_DICTIONARY:
			continue
		
		_add_field_internal(id, saved_props, true)


func _on_add_field_pressed(idx: int, pop: PopupMenu) -> void:
	var field_key: String = pop.get_item_metadata(idx)
	if added_fields.has(field_key) or not body_entries.has(field_key):
		pop.set_item_disabled(idx, true)
		return
	
	_add_field_internal(field_key, DictUtils.EMPTY, false)


func _array_to_typed_string(arr: Array) -> Array[String]:
	var new_arr: Array[String] = []
	if arr.is_empty():
		return new_arr
	var filtered_items: Array = arr.filter(_filter_for_strings)
	new_arr.assign(filtered_items)
	return new_arr


func _filter_for_strings(item: Variant) -> bool:
	return typeof(item) == TYPE_STRING


func _add_field_internal(field_key: String, saved_props: Dictionary, start_collapsed: bool) -> void:
	if submenus.has(field_key):
		var pop: PopupMenu = submenus[field_key]
		for idx in pop.item_count:
			if pop.get_item_metadata(idx) == field_key:
				pop.set_item_disabled(idx, true)
				break
	
	var entry: WizardPropertyEntry
	if _field_pool.has(field_key):
		entry = _field_pool[field_key]
		entry.reset_to_defaults()
		entry.visible = true
		properties_fields.move_child(entry, -1)
	else:
		var data: Dictionary = body_entries.get(field_key, DictUtils.EMPTY)
		entry = WizardPropertyEntry.new(field_key)
		entry.property_title = data.get("display", "[TITLE MISSING]")
		entry.field_tooltip = data.get("tooltip", "")
		
		var props: Dictionary = data.get("properties", DictUtils.EMPTY)
		var property_order: Array[String] = []
		if data.has("property_order") and typeof(data["property_order"]) == TYPE_ARRAY:
			var added_properties: Dictionary[String, bool] = {}
			for property in data["property_order"]:
				var type: int = typeof(property)
				if type == TYPE_STRING:
					if props.has(property) and not added_properties.has(property):
						property_order.append(property)
						added_properties[property] = true
		
		var string_array: Array[String] = _array_to_typed_string(props.keys())
		
		Arrays.append_uniques(property_order, string_array)
		
		for property_id in property_order:
			var dict_data: Variant = props[property_id]
			if dict_data is not Dictionary:
				continue
			
			var dict: Dictionary = dict_data
			match dict.get("mode", -1):
				WizardBodyData.PropertyMode.DROPDOWN:
					var option_data: Variant = dict.get("options", Arrays.EMPTY)
					var default_data: Variant = dict.get("default", 0)
					var default: int = int(default_data) if (typeof(default_data) == TYPE_INT or typeof(default_data) == TYPE_FLOAT) else 0
					if typeof(option_data) == TYPE_ARRAY:
						entry.add_dropdown_property(
								property_id,
								DictUtils.get_string_value(dict, "display", "[MISSING DISPLAY]"),
								option_data,
								default,
								DictUtils.get_string_value(dict, "tooltip"))
						
						if dict.has("enabled_when"):
							var enabled_data: Variant = dict["enabled_when"]
							if enabled_data is Dictionary:
								var enabled_dict: Dictionary = enabled_data
								if enabled_dict.has_all(["property", "is"]) and enabled_dict["property"] is String:
									var op_data: Variant = enabled_dict.get("operator", OP_EQUAL)
									var operator: int = op_data if op_data is int else OP_EQUAL
									entry.add_validation_to(
										property_id,
										enabled_dict["property"],
										enabled_dict["is"],
										operator)
				WizardBodyData.PropertyMode.CHECK:
					var def_data: Variant = dict.get("default", false)
					var default: bool = def_data if typeof(def_data) == TYPE_BOOL else false
					entry.add_check_property(
							property_id,
							DictUtils.get_string_value(dict, "display", "[MISSING DISPLAY]"),
							DictUtils.get_string_value(dict, "check_display"),
							default,
							DictUtils.get_string_value(dict, "tooltip"))
					if dict.has("enabled_when"):
							var enabled_data: Variant = dict["enabled_when"]
							if enabled_data is Dictionary:
								var enabled_dict: Dictionary = enabled_data
								if enabled_dict.has_all(["property", "is"]) and enabled_dict["property"] is String:
									var op_data: Variant = enabled_dict.get("operator", OP_EQUAL)
									var operator: int = op_data if op_data is int else OP_EQUAL
									entry.add_validation_to(
										property_id,
										enabled_dict["property"],
										enabled_dict["is"],
										operator)
				WizardBodyData.PropertyMode.RANGE:
					var n_min: int = 0
					var n_max: int = 100
					var range_data: Variant = dict.get("range", DictUtils.EMPTY)
					var def_data: Variant = dict.get("default", 0)
					var default: int = int(def_data) if (typeof(def_data) == TYPE_INT or typeof(def_data) == TYPE_FLOAT) else 0
					if typeof(range_data) == TYPE_DICTIONARY:
						var min_d: Variant = range_data.get("min", n_min)
						var max_d: Variant = range_data.get("max", n_max)
						if typeof(min_d) == TYPE_INT or typeof(min_d) == TYPE_FLOAT:
							n_min = int(min_d)
						if typeof(max_d) == TYPE_INT or typeof(max_d) == TYPE_FLOAT:
							n_max = int(max_d)
					
					entry.add_range_property(
							property_id,
							DictUtils.get_string_value(dict, "display", "[MISSING DISPLAY]"),
							n_min,
							n_max,
							default,
							DictUtils.get_string_value(dict, "tooltip", ""))
					if dict.has("enabled_when"):
						var enabled_data: Variant = dict["enabled_when"]
						if enabled_data is Dictionary:
							var enabled_dict: Dictionary = enabled_data
							if enabled_dict.has_all(["property", "is"]) and enabled_dict["property"] is String:
								var op_data: Variant = enabled_dict.get("operator", OP_EQUAL)
								var operator: int = op_data if op_data is int else OP_EQUAL
								entry.add_validation_to(
									property_id,
									enabled_dict["property"],
									enabled_dict["is"],
									operator)
				WizardBodyData.PropertyMode.COLORS:
					entry.add_color_property(
							property_id,
							DictUtils.get_string_value(dict, "display", "[MISSING DISPLAY]"),
							DictUtils.get_string_value(dict, "tooltip"))
					if dict.has("enabled_when"):
							var enabled_data: Variant = dict["enabled_when"]
							if enabled_data is Dictionary:
								var enabled_dict: Dictionary = enabled_data
								if enabled_dict.has_all(["property", "is"]) and enabled_dict["property"] is String:
									var op_data: Variant = enabled_dict.get("operator", OP_EQUAL)
									var operator: int = op_data if op_data is int else OP_EQUAL
									entry.add_validation_to(
										property_id,
										enabled_dict["property"],
										enabled_dict["is"],
										operator)
				WizardBodyData.PropertyMode.MULTI_SELECT:
					var opt_data: Variant = dict.get("options", Arrays.EMPTY)
					var options: Array = opt_data if typeof(opt_data) == TYPE_ARRAY else Arrays.EMPTY
					entry.add_multicheck_property(
							property_id,
							DictUtils.get_string_value(dict, "display", "[MISSING DISPLAY]"),
							options,
							DictUtils.get_string_value(dict, "tooltip", ""))
					if dict.has("enabled_when"):
							var enabled_data: Variant = dict["enabled_when"]
							if enabled_data is Dictionary:
								var enabled_dict: Dictionary = enabled_data
								if enabled_dict.has_all(["property", "is"]) and enabled_dict["property"] is String:
									var op_data: Variant = enabled_dict.get("operator", OP_EQUAL)
									var operator: int = op_data if op_data is int else OP_EQUAL
									entry.add_validation_to(
										property_id,
										enabled_dict["property"],
										enabled_dict["is"],
										operator)
		
		properties_fields.add_child(entry)
		entry.remove_property.connect(_on_remove_field_pressed)
		_field_pool[field_key] = entry
	
	if not saved_props.is_empty():
		var props: Dictionary = body_entries.get(field_key, DictUtils.EMPTY).get("properties", DictUtils.EMPTY)
		for property_id in saved_props:
			if not props.has(property_id):
				continue
			var dict: Variant = props[property_id]
			if typeof(dict) != TYPE_DICTIONARY:
				continue
			var saved_val: Variant = saved_props[property_id]
			match dict.get("mode", -1):
				WizardBodyData.PropertyMode.DROPDOWN:
					if typeof(saved_val) == TYPE_STRING:
						entry.select_dropdown_property(property_id, saved_val)
				WizardBodyData.PropertyMode.CHECK:
					if typeof(saved_val) == TYPE_BOOL:
						entry.set_check_property(property_id, saved_val)
				WizardBodyData.PropertyMode.RANGE:
					if typeof(saved_val) == TYPE_INT or typeof(saved_val) == TYPE_FLOAT:
						entry.set_range_property(property_id, int(saved_val))
				WizardBodyData.PropertyMode.COLORS:
					if typeof(saved_val) == TYPE_ARRAY:
						entry.set_color_property(property_id, saved_val)
				WizardBodyData.PropertyMode.MULTI_SELECT:
					if typeof(saved_val) == TYPE_ARRAY:
						entry.set_multi_select_property(property_id, saved_val)
	
	entry.collapsed = start_collapsed
	entry._update_dependants()
	added_fields[field_key] = entry


func _deactivate_field(field_id: String) -> void:
	var ctrl: Control = added_fields[field_id]
	ctrl.visible = false
	added_fields.erase(field_id)
	
	if submenus.has(field_id):
		var s: PopupMenu = submenus[field_id]
		for idx in s.item_count:
			if s.get_item_metadata(idx) == field_id:
				s.set_item_disabled(idx, false)
				break


func _on_remove_field_pressed(field_id: String) -> void:
	if not added_fields.has(field_id):
		return
	_deactivate_field(field_id)
