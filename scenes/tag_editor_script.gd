extends VBoxContainer


var current_tag: String = ""
var current_id: int = -1
var initial_parents: Array[int] = []
var initial_aliases: Array[int] = []
var initial_suggestions: Array[int] = []
var initial_groups: Array[int] = []


@onready var add_parent_ln_edt: LineEdit = $MainContainer/InfoContainer/RelatedContainer/ParentsContainer/AddParentLnEdt
@onready var add_sugg_ln_edt: LineEdit = $MainContainer/InfoContainer/RelatedContainer/SuggestionsContainer/AddSuggLnEdt
@onready var tag_title_lbl: Label = $MainContainer/InfoContainer/BasicsContainer/NameContainer/TagTitleLbl
@onready var category_opt_btn: OptionButton = $MainContainer/InfoContainer/BasicsContainer/NameContainer/CategoryPnl/MainContainer/CategoryOptBtn
@onready var priority_spn_bx: SpinBox = $MainContainer/InfoContainer/BasicsContainer/NameContainer/PriorityPanel/MainContainer/PrioritySpnBx
@onready var group_opt_btn: OptionButton = $MainContainer/InfoContainer/BasicsContainer/NameContainer/GroupPanel/MainContainer/GroupOptBtn
@onready var aliases_tree: Tree = $MainContainer/InfoContainer/BasicsContainer/NameContainer/AliasesContainer/AliasesTree
@onready var add_alias_ln_edt: LineEdit = $MainContainer/InfoContainer/BasicsContainer/NameContainer/AliasesContainer/AddAliasLnEdt
@onready var search_group_ln_edt: LineEdit = $MainContainer/InfoContainer/BasicsContainer/GrSuggestionsContainer/SearchGroupLnEdt
@onready var gr_sugg_tree: Tree = $MainContainer/InfoContainer/BasicsContainer/GrSuggestionsContainer/GrSuggTree
@onready var parents: Tree = $MainContainer/InfoContainer/RelatedContainer/ParentsContainer/Parents
@onready var suggestions_tree: Tree = $MainContainer/InfoContainer/RelatedContainer/SuggestionsContainer/SuggestionsTree
@onready var save_tag_btn: Button = $MainContainer/WikiContainer/TitleContainer/SaveTagBtn
@onready var close_editor_btn: Button = $MainContainer/WikiContainer/TitleContainer/CloseEditorBtn
@onready var wiki_txt_edt: TextEdit = $MainContainer/WikiContainer/PanelContainer/WikiTxtEdt
@onready var tooltip_ln_edt: LineEdit = $MainContainer/WikiContainer/TooltipLnEdt
@onready var saved_notification: PanelContainer = $MainContainer/WikiContainer/TitleContainer/SaveTagBtn/SavedNotification
@onready var is_valid_chk_bx: CheckBox = $MainContainer/InfoContainer/BasicsContainer/NameContainer/ValidPanel/IsValidChkBx
@onready var dl_esix_btn: Button = $MainContainer/WikiContainer/TitleContainer/DlESixBtn
@onready var preview_button: Button = $MainContainer/WikiContainer/TitleContainer/PreviewButton
@onready var wiki_preview_rtl: RichTextLabel = $MainContainer/WikiContainer/PanelContainer/WikiPreview


func _ready() -> void:
	if not SingletonManager.TagIt.is_singleton_ready():
		await SingletonManager.TagIt.singleton_finished
	
	load_tag_groups()
	load_categories()
	saved_notification.visible = false
	group_opt_btn.get_popup().max_size.y = 300
	category_opt_btn.get_popup().max_size.y = 300
	dl_esix_btn.pressed.connect(_on_dl_esix_btn_pressed)
	save_tag_btn.pressed.connect(on_save_tag_pressed)
	add_alias_ln_edt.text_submitted.connect(on_alias_submitted)
	add_parent_ln_edt.text_submitted.connect(on_parent_submitted)
	add_sugg_ln_edt.text_submitted.connect(on_suggestion_submitted)
	add_parent_ln_edt.timer_finished.connect(on_search_timer_timeout.bind(add_parent_ln_edt))
	add_sugg_ln_edt.timer_finished.connect(on_search_timer_timeout.bind(add_sugg_ln_edt))
	search_group_ln_edt.text_changed.connect(_on_search_group_text_changed)
	preview_button.toggled.connect(_on_preview_toggled)
	
	SingletonManager.TagIt.category_created.connect(on_category_created)
	SingletonManager.TagIt.category_icon_updated.connect(on_icon_updated)
	SingletonManager.TagIt.category_deleted.connect(on_category_deleted)
	SingletonManager.TagIt.group_created.connect(on_group_created)
	SingletonManager.TagIt.group_deleted.connect(on_group_deleted)
	SingletonManager.eSixAPI.wiki_responded.connect(_on_wiki_responded)


func _on_preview_toggled(toggled: bool) -> void:
	wiki_preview_rtl.text = ""
	
	if toggled:
		wiki_preview_rtl.append_text(wiki_txt_edt.text)
		preview_button.icon = preload("res://icons/preview_icon.svg")
		preview_button.self_modulate = Color(0.486, 0.949, 0.855)
	else:
		preview_button.icon = preload("res://icons/preview_off_icon.svg")
		preview_button.self_modulate = Color.WHITE
	
	wiki_preview_rtl.visible = toggled
	wiki_txt_edt.visible = not toggled


func on_save_tag_pressed() -> void:
	var wiki_text: String = wiki_txt_edt.text.strip_edges()
	var text_tooltip: String = tooltip_ln_edt.text.strip_edges()
	
	SingletonManager.TagIt.set_tag_valid(
		current_id,
		is_valid_chk_bx.button_pressed)
	
	@warning_ignore("incompatible_ternary")
	SingletonManager.TagIt.update_tag_data(
		current_id,
		{
			"category_id": category_opt_btn.get_item_id(category_opt_btn.selected),
			"description": wiki_text if not wiki_text.is_empty() else null,
			"tooltip": text_tooltip if not text_tooltip.is_empty() else null,
			"priority": int(priority_spn_bx.value),
			"group_id": group_opt_btn.get_item_id(group_opt_btn.selected) if 0 < group_opt_btn.selected else null})
	
	var remove_parents = initial_parents.duplicate()
	var add_parents: Array[String] = parents.get_new_tags()
	
	var remove_suggestions = initial_suggestions.duplicate()
	var add_suggestions: Array[String] = suggestions_tree.get_new_tags()
	
	var remove_aliases = initial_aliases.duplicate()
	var add_aliases: Array[String] = aliases_tree.get_new_tags()
	
	var checked_groups: Array[int] = gr_sugg_tree.get_checked_groups()
	var add_groups: Array[int] = checked_groups.duplicate()
	Arrays.subtract_array(add_groups, initial_groups)
	
	var remove_groups: Array[int] = initial_groups.duplicate()
	Arrays.subtract_array(remove_groups, checked_groups)
	
	Arrays.subtract_array(remove_parents, parents.get_existing_ids())
	Arrays.subtract_array(remove_aliases, aliases_tree.get_existing_ids())
	Arrays.subtract_array(remove_suggestions, suggestions_tree.get_existing_ids())
	
	if not remove_parents.is_empty():
		SingletonManager.TagIt.remove_parents(current_id, remove_parents)
	
	if not add_parents.is_empty():
		SingletonManager.TagIt.add_parents(current_id, add_parents)
	
	if not remove_aliases.is_empty():
		SingletonManager.TagIt.remove_aliases(remove_aliases)
	
	if not add_aliases.is_empty():
		SingletonManager.TagIt.add_aliases(add_aliases, tag_title_lbl.text.to_lower())
	
	if not remove_suggestions.is_empty():
		SingletonManager.TagIt.remove_suggestions(current_id, remove_suggestions)
	
	if not add_suggestions.is_empty():
		SingletonManager.TagIt.add_suggestions(current_id, add_suggestions)
	
	if not remove_groups.is_empty():
		SingletonManager.TagIt.remove_group_suggestions(current_id, remove_groups)
	
	if not add_groups.is_empty():
		SingletonManager.TagIt.add_group_suggestions(current_id, add_groups)
	
	var refreshed_data: Dictionary = SingletonManager.TagIt.get_tag_data(current_id)
	initial_parents = refreshed_data["parents"]
	initial_aliases = refreshed_data["aliases"]
	initial_suggestions = refreshed_data["suggestions"]
	initial_groups = refreshed_data["suggested_groups"]
	
	saved_notification.visible = true
	save_tag_btn.disabled = true
	
	var tween_slide := get_tree().create_tween()
	
	tween_slide.tween_property(saved_notification, "modulate", Color.TRANSPARENT, 1.5)
	tween_slide.set_parallel()
	tween_slide.tween_property(saved_notification, "position", Vector2(-28, 75), 1.5)
	
	await tween_slide.finished
	
	saved_notification.visible = false
	saved_notification.modulate = Color.WHITE
	saved_notification.position = Vector2(-28, 35)
	save_tag_btn.disabled = false


func _on_dl_esix_btn_pressed() -> void:
	dl_esix_btn.disabled = true
	
	SingletonManager.eSixAPI.search_for_wiki(current_tag.replace(" ", "_"))


func _on_wiki_responded(tag: String, wiki: String, parent_array: PackedStringArray, aliases: PackedStringArray, suggestions: PackedStringArray) -> void:
	dl_esix_btn.disabled = false
	
	if not Strings.nocasecmp_equal(current_tag.replace(" ", "_"), tag):
		return
	
	wiki_txt_edt.text = wiki
	
	for parent in parent_array:
		var clean_parent: String = parent.replace("_", " ")
		if clean_parent == current_tag:
			continue
		if not parents.has_tag(clean_parent):
			parents.add_tag(clean_parent)
	
	for alias in aliases:
		var clean_alias: String = alias.replace("_", " ")
		if clean_alias == current_tag:
			continue
		if not aliases_tree.has_tag(clean_alias):
			aliases_tree.add_tag(clean_alias)
	
	for suggestion in suggestions:
		var clean_suggestion: String = suggestion.replace("_", " ")
		if clean_suggestion == current_tag:
			continue
		if not suggestions_tree.has_tag(clean_suggestion):
			suggestions_tree.add_tag(clean_suggestion)


func on_alias_submitted(alias_text: String) -> void:
	var new_alias: String = alias_text.strip_edges().to_lower()
	add_alias_ln_edt.clear()
	if new_alias.is_empty() or aliases_tree.has_tag(new_alias) or new_alias == current_tag:
		return
	
	aliases_tree.add_tag(new_alias)


func on_parent_submitted(parent_text: String) -> void:
	var new_parent: String = parent_text.strip_edges().to_lower()
	add_parent_ln_edt.clear()
	if new_parent.is_empty() or parents.has_tag(new_parent) or new_parent == current_tag:
		return
	if SingletonManager.TagIt.has_tag(new_parent) and SingletonManager.TagIt.has_alias(SingletonManager.TagIt.get_tag_id(new_parent)):
		parents.add_tag(SingletonManager.TagIt.get_alias_name(new_parent))
	else:
		parents.add_tag(new_parent)


func on_suggestion_submitted(suggestion_text: String) -> void:
	var new_sugg: String = suggestion_text.strip_edges().to_lower()
	add_sugg_ln_edt.clear()
	if new_sugg.is_empty() or suggestions_tree.has_tag(new_sugg) or new_sugg == current_tag:
		return
	
	if SingletonManager.TagIt.has_tag(new_sugg) and SingletonManager.TagIt.has_alias(SingletonManager.TagIt.get_tag_id(new_sugg)):
		suggestions_tree.add_tag(SingletonManager.TagIt.get_alias_name(new_sugg))
	else:
		suggestions_tree.add_tag(new_sugg)


func on_category_created(cat_id: int) -> void:
	var cat_data := SingletonManager.TagIt.get_category_data(cat_id)
	category_opt_btn.add_icon_item(
			SingletonManager.TagIt.get_icon_texture(cat_data["icon_id"]),
			cat_data["name"],
			cat_id)


func on_category_deleted(category: int) -> void:
	for item in range(category_opt_btn.item_count):
		if category_opt_btn.get_item_id(item) == category:
			category_opt_btn.remove_item(item)
			break


func on_icon_updated(cat_id: int, icon_id: int) -> void:
	for item in range(category_opt_btn.item_count):
		if category_opt_btn.get_item_id(item) == cat_id:
			category_opt_btn.set_item_icon(item, SingletonManager.TagIt.get_icon_texture(icon_id))
			break


func load_categories() -> void:
	category_opt_btn.clear()
	var categories := SingletonManager.TagIt.get_categories()
	for category in categories:
		category_opt_btn.add_icon_item(
				SingletonManager.TagIt.get_icon_texture(categories[category]["icon_id"]),
				categories[category]["name"],
				category)


func load_tag_groups() -> void:
	group_opt_btn.clear()
	gr_sugg_tree.clear_groups()
	group_opt_btn.add_item(" - N/A -", 0)
	
	var tag_groups := SingletonManager.TagIt.get_tag_groups()
	var name_id: Array[Array] = []
	
	for group_id in tag_groups:
		name_id.append([group_id, tag_groups[group_id]["name"]])
	
	name_id.sort_custom(_sort_groups_array)
	
	for group in name_id:
		group_opt_btn.add_item(group[1], group[0])
		gr_sugg_tree.add_group(group[0], group[1])


func _sort_groups_array(a: Array, b: Array) -> bool:
	return a[1].naturalnocasecmp_to(b[1]) < 0


func on_group_created(group_id: int, group_name: String) -> void:
	var all_groups: Array[Array] = []
	var selected_group: int = -1 if group_opt_btn.selected == -1 else group_opt_btn.get_item_id(group_opt_btn.selected)
	
	for group in range(group_opt_btn.item_count):
		all_groups.append([group_opt_btn.get_item_id(group), group_opt_btn.get_item_text(group)])
	
	all_groups.append([group_id, group_name])
	
	all_groups.sort_custom(_sort_groups_array)
	
	group_opt_btn.clear()
	
	for grp in all_groups:
		group_opt_btn.add_item(grp[1], grp[0])
	
	select_group(selected_group)
	insert_tree_group_sorted(group_name, group_id)


func _on_search_group_text_changed(text: String) -> void:
	gr_sugg_tree.search_group(text.strip_edges().to_lower())


func insert_tree_group_sorted(item_text: String, item_id: int) -> void:
	var target_index: int = 0
	
	for item in gr_sugg_tree.get_root().get_children():
		# We look through the items until we find the correct index
		if item.get_text(0).naturalnocasecmp_to(item_text) > 0:
			break
		else:
			target_index += 1
	
	# We don't create the item until now to possibly save 1 loop.
	var new_item: TreeItem = gr_sugg_tree.get_root().create_child()
	new_item.set_cell_mode(0, TreeItem.CELL_MODE_CHECK)
	
	new_item.set_text(0, item_text)
	
	new_item.set_metadata(0, item_id)
	
	new_item.set_editable(0, true)
	
	if target_index != new_item.get_index(): # We need to move it
		if target_index == 0:
			new_item.move_before(gr_sugg_tree.get_root().get_child(0))
		else:
			new_item.move_after(gr_sugg_tree.get_root().get_child(target_index - 1))


func on_group_deleted(group_id: int) -> void:
	for idx in range(group_opt_btn.item_count):
		if group_opt_btn.get_item_id(idx) == group_id:
			group_opt_btn.remove_item(idx)
			break
	gr_sugg_tree.remove_group(group_id)


func clear_trees() -> void:
	gr_sugg_tree.reset_groups()
	parents.clear_tags()
	suggestions_tree.clear_tags()
	aliases_tree.clear_tags()


func load_tag(tag_id: int) -> void:
	var tag_data := SingletonManager.TagIt.get_tag_data(tag_id)
	current_id = tag_id
	current_tag = tag_data["tag"]
	clear_all()
	
	tag_title_lbl.text = Strings.title_case(tag_data["tag"])
	initial_parents = tag_data["parents"]
	initial_aliases = tag_data["aliases"]
	initial_suggestions = tag_data["suggestions"]
	initial_groups = tag_data["suggested_groups"]
	
	select_category(tag_data["category"])
	
	priority_spn_bx.value = tag_data["priority"]
	
	if tag_data["group"] != null and 0 < tag_data["group"]:
		select_group(tag_data["group"])
	else:
		group_opt_btn.select(0)
	
	var aliases_dict: Dictionary = SingletonManager.TagIt.get_tags_name(tag_data["aliases"])
	var suggestions_dict: Dictionary = SingletonManager.TagIt.get_tags_name(tag_data["suggestions"])
	var parents_dict: Dictionary = SingletonManager.TagIt.get_tags_name(tag_data["parents"])
	
	for alias_id in aliases_dict:
		aliases_tree.add_tag(
				aliases_dict[alias_id],
				alias_id)
	
	for parent_id in parents_dict:
		parents.add_tag(
				parents_dict[parent_id],
				parent_id)
	
	for group_id in tag_data["suggested_groups"]:
		gr_sugg_tree.select_group(group_id, true)
	
	for suggestion_id in suggestions_dict:
		suggestions_tree.add_tag(
				suggestions_dict[suggestion_id],
				suggestion_id)

	wiki_txt_edt.text = tag_data["description"]

	tooltip_ln_edt.text = tag_data["tooltip"]
	is_valid_chk_bx.button_pressed = bool(tag_data["is_valid"])


func select_group(group_id: int) -> void:
	if group_id == -1:
		group_opt_btn.select(-1)
		return
	
	for item in range(group_opt_btn.item_count):
		if group_opt_btn.get_item_id(item) == group_id:
			group_opt_btn.select(item)
			break


func select_category(cat_id: int) -> void:
	for cat in range(category_opt_btn.item_count):
		if category_opt_btn.get_item_id(cat) == cat_id:
			category_opt_btn.select(cat)
			break


func on_search_timer_timeout(search_line: LineEdit) -> void:
	if not search_line.has_focus():
		return
	
	var clean_text: String = search_line.text.strip_edges().to_lower()
	var prefix: bool = clean_text.ends_with(DataManager.SEARCH_WILDCARD)
	var suffix: bool = clean_text.begins_with(DataManager.SEARCH_WILDCARD)
	
	search_line.clear_list()
	
	if prefix:
		clean_text = clean_text.trim_prefix(DataManager.SEARCH_WILDCARD).strip_edges(true, false)
	if suffix:
		clean_text = clean_text.trim_suffix(DataManager.SEARCH_WILDCARD).strip_edges(false, true)
	
	while clean_text.begins_with(DataManager.SEARCH_WILDCARD):
		clean_text = clean_text.trim_prefix(DataManager.SEARCH_WILDCARD).strip_edges(true, false)
	
	while clean_text.ends_with(DataManager.SEARCH_WILDCARD):
		clean_text = clean_text.trim_suffix(DataManager.SEARCH_WILDCARD).strip_edges(false, true)
	
	if clean_text.is_empty():
		return
	
	var results: PackedStringArray = []
	
	if prefix and suffix:
		results = SingletonManager.TagIt.search_for_tag_contains(clean_text, search_line.item_limit, true)
	elif suffix:
		results = SingletonManager.TagIt.search_for_tag_suffix(clean_text, search_line.item_limit, true)
	else:
		results = SingletonManager.TagIt.search_for_tag_prefix(clean_text, search_line.item_limit, true)
	
	if not results.is_empty():
		for tag in results:
			search_line.add_item(
				tag,
				SingletonManager.TagIt.get_alias_name(tag) if SingletonManager.TagIt.has_alias(SingletonManager.TagIt.get_tag_id(tag)) else "")
		search_line.show_items()
	
	#if not results.is_empty():
		#search_line.add_items(results)
		#search_line.show_items()


func clear_all() -> void:
	clear_trees()
	if preview_button.button_pressed:
		preview_button.button_pressed = false
	category_opt_btn.select(category_opt_btn.item_count - 1)
	group_opt_btn.select(group_opt_btn.item_count - 1)
	priority_spn_bx.value = 0
	wiki_txt_edt.clear()
	tooltip_ln_edt.clear()
	add_alias_ln_edt.clear()
	add_parent_ln_edt.clear()
	add_sugg_ln_edt.clear()
	search_group_ln_edt.clear()
	is_valid_chk_bx.button_pressed = false
