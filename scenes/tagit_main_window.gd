extends Control


signal _startup_data_loaded(data: Dictionary)

# ----- Scene Preload -----
const CREATE_GROUP_DIALOG = preload("res://scenes/dialogs/create_group_dialog.tscn")
const NEW_TAG_DIALOG = preload("res://scenes/dialogs/new_tag_dialog.tscn")
const ICON_SELECTION_DIALOG = preload("res://scenes/dialogs/icon_selection_dialog.tscn")
const SITE_CONFIRMATION_DIALOG = preload("res://scenes/dialogs/site_confirmation_dialog.tscn")
const SET_DESC_CATEGORY_DIALOG = preload("res://scenes/dialogs/set_desc_category_dialog.tscn")
const COLOR_PICKER_DIALOG = preload("res://scenes/dialogs/color_picker_dialog.tscn")
const NEW_ALIAS_CONFIRM_DIALOG = preload("res://scenes/dialogs/new_alias_confirm_dialog.tscn")
const CARD_DECK = preload("uid://cfvp8qiqp8y71")
const PROJECT_SAVE = preload("uid://cjxfucvnmwpd1")

const SUGGENSTION_BLACKLIST = preload("res://scenes/suggenstion_blacklist.tscn")
const TEXT_LOADER = preload("res://scenes/text_loader.tscn")
const TAG_EXPORTER = preload("res://scenes/tag_exporter.tscn")
const ABOUT_WINDOW = preload("res://scenes/help_window.tscn")
# ----- Script Preload -----
const LineConfirmationDialog = preload("res://scenes/dialogs/line_confirmation_dialog.gd")
const UnsavedConfirmationDialog = preload("res://scenes/dialogs/unsaved_confirmation_dialog.gd")
# ----- Resource Preload -----
const EXPAND_DOWN_ICON = preload("res://icons/expand_down_icon.svg")
const EXPAND_UP_ICON = preload("res://icons/expand_up_icon.svg")

@export var search_time: float = 0.3

var _saving: bool = false # Used if a save instance is on screen.
var _save_required: bool = false
var _backup_required: bool = false

var _block_events: bool = false:
	set(is_blocking):
		_block_events = is_blocking
		set_process_input(!is_blocking)
		match tab_bar.current_tab:
			0:
				tagger_container.set_process_input(!is_blocking)
			1:
				wiki_panel.set_process_input(!is_blocking)
			3:
				tools_panel.set_process_input(!is_blocking)
var _help_pressed: bool = false
var _close_signaled: bool = false:
	set(c):
		_close_signaled = c
		TagIt._close_signaled = c
var _cleanup_timeout: bool = false
var _sorting_displayed: bool = false

var TagIt: DataManager = SingletonManager.TagIt

var selector: Control = null:
	set(new_selector):
		selector = new_selector
		_block_events = selector != null
		menu_button.set_disable_shortcuts(selector != null)
		help_button.set_disable_shortcuts(selector != null)

var loaded_project: TagItProject

var icon_range: Array[int] = []

var current_project_uuid: String = "":
	set(t):
		return
	get():
		if loaded_project != null:
			return loaded_project._uuid
		return ""
var current_title: String = "":
	set(t):
		return
	get():
		if loaded_project != null:
			return loaded_project.title
		return ""
var current_description: String = "":
	set(d):
		return
	get():
		if loaded_project != null:
			return loaded_project.description
		return ""

var hydrus_connected: bool = false:
	set(connection):
		hydrus_connected = connection
		TagIt._hydrus_connected = connection
var loading_image: bool = false

var prio_list_node: Control = null
var sort_submenu: PopupMenu = null

var project_backup: AutoSave = null
var project_index: TagItProjectResource = null

# ----- Windows -----
@onready var tagger_container: PanelContainer = $MainContainer/TaggerContainer
@onready var wiki_panel: PanelContainer = $MainContainer/WikiPanel
@onready var tags_panel: PanelContainer = $MainContainer/TagsPanel
@onready var tools_panel: PanelContainer = $MainContainer/ToolsPanel
@onready var settings_panel: PanelContainer = $MainContainer/SettingsPanel
# -------------------

# --- Quick Access ---
@onready var template_btn: Button = $MainContainer/MenuMargin/MenuContainer/QuickAccessCtnr/TemplateBtn
# --------------------

# ----- Tagger -----
@onready var new_alt_list_btn: Button = $MainContainer/MenuMargin/MenuContainer/QuickAccessCtnr/NewAltListBtn
@onready var open_project_btn: Button = $MainContainer/MenuMargin/MenuContainer/QuickAccessCtnr/OpenBtn
@onready var save_btn: Button = $MainContainer/MenuMargin/MenuContainer/QuickAccessCtnr/SaveBtn
@onready var new_btn: Button = $MainContainer/MenuMargin/MenuContainer/QuickAccessCtnr/NewBtn
@onready var wizard_btn: Button = $MainContainer/MenuMargin/MenuContainer/QuickAccessCtnr/WizardBtn
@onready var menu_button: MenuButton = $MainContainer/MenuMargin/MenuContainer/MenuButtonCont/MenuButton
@onready var help_button: MenuButton = $MainContainer/MenuMargin/MenuContainer/MenuButtonCont/HelpButton
# ----------------

# ----- Tag Review -----
@onready var new_tag_btn: Button = $MainContainer/TagsPanel/TagsMargin/TagSearchContainer/MenuContainer/ButtonButtons/NewTagBtn
@onready var all_tags_tree: Tree = $MainContainer/TagsPanel/TagsMargin/TagSearchContainer/AllTagsTree
@onready var tag_editor: VBoxContainer = $MainContainer/TagsPanel/TagsMargin/TagEditContainer
@onready var tag_searcher: Control = $MainContainer/TagsPanel/TagsMargin/TagSearchContainer
@onready var save_tag_btn: Button = $MainContainer/TagsPanel/TagsMargin/TagEditContainer/MainContainer/WikiContainer/TitleContainer/SaveTagBtn
@onready var close_editor_btn: Button = $MainContainer/TagsPanel/TagsMargin/TagEditContainer/MainContainer/WikiContainer/TitleContainer/CloseEditorBtn
@onready var all_tags_search_ln_edt: LineEdit = $MainContainer/TagsPanel/TagsMargin/TagSearchContainer/MenuContainer/AllTagsSearchLnEdt
@onready var tag_search_container: Control = $MainContainer/TagsPanel/TagsMargin/TagSearchContainer
@onready var export_tag_btn: MenuButton = $MainContainer/TagsPanel/TagsMargin/TagSearchContainer/MenuContainer/ButtonButtons/ExportTagBtn
# ----------------

# ----- Backworkers -----
@onready var hydrus_images: HydrusWorker = $HydrusNode
@onready var hydrus_requester: HTTPRequest = $HydrusRequester
@onready var hydrus_large_image: HTTPRequest = $HydrusLargeImage
@onready var backup_timer: Timer = $BackupTimer
# -----------------------

@onready var tab_bar: TabBar = $MainContainer/MenuMargin/MenuContainer/TabBar


func _ready() -> void:
	TagIt = SingletonManager.TagIt
	var window := get_window()
	window.title = "TagIt - New Project"
	window.min_size = Vector2i(1280, 720)
	hide_all_sections()
	tab_bar.current_tab = 0
	on_tab_changed(0)
	if OS.has_feature("editor"):
		TagIt.show_splash()
	
	if not TagIt.is_singleton_ready():
		await TagIt.singleton_finished
	
	loaded_project = TagItProject.new()
	
	var startup_task_id: int = WorkerThreadPool.add_task(_load_startup_data_worker)
	var startup_data: Dictionary = await _startup_data_loaded
	WorkerThreadPool.wait_for_task_completion(startup_task_id)
	
	project_index = startup_data["project_index"]
	project_backup = startup_data["project_backup"]
	var shortcuts: Dictionary = startup_data["shortcuts"]
	var configured_splash_time: float = startup_data["splash_time"]
	
	sort_submenu = PopupMenu.new()
	sort_submenu.add_item("Alphabetically", 0)
	sort_submenu.add_item("Category", 1)
	sort_submenu.add_item("Custom", 2)
	sort_submenu.add_separator("", 100)
	sort_submenu.add_item("- Configure Custom Sort -", 3)
	sort_submenu.id_pressed.connect(_on_sort_submenu_id_selected)
	menu_button.get_popup().set_item_submenu_node(7, sort_submenu)
	
	tag_searcher.visible = true
	tag_editor.visible = false
	
	generate_icon_range()
	await get_tree().process_frame
	
	var menu_popup: PopupMenu = menu_button.get_popup()
	
	menu_popup.set_item_shortcut(0, shortcuts["new_list"])
	menu_popup.set_item_shortcut(1, shortcuts["new_alt_list"])
	menu_popup.set_item_shortcut(2, shortcuts["save_list"])
	menu_popup.set_item_shortcut(3, shortcuts["save_list_as"])
	menu_popup.set_item_shortcut(4, shortcuts["open_list"])
	menu_popup.set_item_shortcut(10, shortcuts["add_template"])
	menu_popup.set_item_shortcut(11, shortcuts["import_text"])
	menu_popup.set_item_shortcut(14, shortcuts["quit"])
	
	var help_p: PopupMenu = help_button.get_popup()
	var help_idx: int = help_p.get_item_index(0)
	var recreate_idx: int = help_p.get_item_index(1)
	
	help_p.set_item_tooltip(
			recreate_idx,
			"If your projects disappear, you can try
			rebuilding the index to see if the files
			still exist.")
	help_p.set_item_shortcut(
			help_idx,
			shortcuts["about"])
	
	# --- Loading and applying TagIt saved settings ---
	$MainContainer/TaggerContainer/MainMargin/Containers/TagsContainer.size.x = TagIt.settings.tag_container_width
	backup_timer.wait_time = maxf(60.0, float(TagIt.settings.backup_frequency) * 60.0)
	
	# Checking for autosaves
	if not project_backup.exited_correctly:
		tagger_container.set_tags_of_list("", project_backup.main_list)
		for list_id in project_backup.lists:
			tagger_container.set_tags_of_list(
					list_id,
					project_backup.lists[list_id],
					true)
		
		var restored_project: TagItProject = startup_data["restored_project"]
		if restored_project != null:
			loaded_project._uuid = project_backup.project_uuid
			get_window().title = "TagIt - " + restored_project.title
			
			tagger_container.restore_from_project(restored_project)
			loaded_project = restored_project
		
		set_save_required(true)
		await get_tree().process_frame
	
	# --- Window ---
	get_viewport().files_dropped.connect(_on_files_dropped)
	# --- Tagger ---
	template_btn.pressed.connect(on_menu_button_id_selected.bind(9))
	new_alt_list_btn.pressed.connect(on_menu_button_id_selected.bind(14))
	tab_bar.tab_changed.connect(on_tab_changed)
	open_project_btn.pressed.connect(on_menu_button_id_selected.bind(2))
	save_btn.pressed.connect(on_menu_button_id_selected.bind(1))
	new_btn.pressed.connect(on_menu_button_id_selected.bind(0))
	wizard_btn.pressed.connect(on_menu_button_id_selected.bind(8))
	menu_button.get_popup().id_pressed.connect(on_menu_button_id_selected)
	help_button.get_popup().id_pressed.connect(on_help_id_pressed)
	tagger_container.list_changed.connect(_list_changed)
	tagger_container.create_single_alt_pressed.connect(_prompt_alt_list)
	tagger_container.search_in_wiki_pressed.connect(_on_search_in_wiki_pressed)
	# --- Edit Tag ---
	all_tags_search_ln_edt.text_submitted.connect(on_search_text_submitted)
	new_tag_btn.pressed.connect(on_new_tag_pressed)
	close_editor_btn.pressed.connect(close_tag_editor)
	all_tags_tree.edit_tag_pressed.connect(on_edit_tag_pressed)
	all_tags_tree.export_tag_pressed.connect(on_export_tag_pressed)
	all_tags_tree.delete_tag_pressed.connect(on_delete_tag_pressed)
	export_tag_btn.get_popup().id_pressed.connect(on_export_button_id_pressed)
	$MainContainer/TagsPanel/TagsMargin/TagSearchContainer/MenuContainer/ButtonButtons/ImportMenuBtn.get_popup().id_pressed.connect(on_import_button_id_pressed)
	
	# --- Tools ---
	tools_panel.tags_requested.connect(_on_tool_tag_requested)
	
	# -- Others --
	backup_timer.timeout.connect(_on_backup_timer_timeout)
	
	TagIt.tag_updated.connect(on_tag_updated)
	TagIt.icon_created.connect(_on_icon_created_or_deleted)
	TagIt.icon_deleted.connect(_on_icon_created_or_deleted)
	TagIt.settings.backup_time_changed.connect(_on_backup_timer_changed)
	
	project_backup.exited_correctly = false # Set just in case.
	
	var remaining_splash_time: float = configured_splash_time - TagIt.get_splash_display_time()
	
	if 0.1 < remaining_splash_time:
		await get_tree().create_timer(remaining_splash_time).timeout
	
	TagIt.hide_splash()
	
	if TagIt.settings.news_shown < DataManager.TAGIT_VERSION_ARRAY:
		_block_events = true
		var news_window: PanelContainer = preload("res://scenes/update_window.tscn").instantiate()
		news_window.window_closed.connect(_on_news_closed)
		add_child(news_window)
		news_window.visible = true
	
	if TagIt.settings.load_wiki_images and TagIt.settings.has_valid_hydrus_login():
		settings_panel.hydrus_connection = settings_panel.ConnectionStatus.CONNECTING
		var connection: bool = await hydrus_images.connect_to_hydrus(
				TagIt.settings.hydrus_port,
				TagIt.settings.hydrus_key)
		if connection:
			hydrus_connected = connection
		else:
			settings_panel.hydrus_connection = settings_panel.ConnectionStatus.DISCONNECTED


func _input(event: InputEvent) -> void:
	var _local_consumed: bool = false
	
	if event is InputEventKey: # General Input
		if event.echo or not event.pressed:
			return
		
		if event.ctrl_pressed and not event.alt_pressed:
			if event.keycode == KEY_TAB:
				if not tab_bar.has_focus():
					tab_bar.grab_focus()
				if Input.is_key_pressed(KEY_SHIFT):
					tab_bar.current_tab = posmod(tab_bar.current_tab - 1, 5)
				else:
					tab_bar.current_tab = posmod(tab_bar.current_tab + 1, 5)
				_local_consumed = true
			
		elif event.alt_pressed and not event.ctrl_pressed:
			if event.keycode == KEY_M:
				menu_button.get_popup().grab_focus()
				menu_button.show_popup()
				menu_button.get_popup().set_focused_item(0)
				_local_consumed = true
			elif event.keycode == KEY_H:
				help_button.get_popup().grab_focus()
				help_button.show_popup()
				help_button.get_popup().set_focused_item(0)
				_local_consumed = true
		
	if _local_consumed:
		get_viewport().set_input_as_handled()


func _load_startup_data_worker() -> void:
	var idx: TagItProjectResource = TagItProjectResource.get_projects()
	idx.validate_projects()
	
	var backup: AutoSave = AutoSave.get_autosave_file()
	var restored: TagItProject = null
	if not backup.exited_correctly and not backup.project_uuid.is_empty():
		if idx.project_exists(backup.project_uuid):
			restored = idx.get_project_data(backup.project_uuid)
	
	var cfg: ConfigFile = DataManager.get_app_config()
	var splash_time: float = maxf(0.0, cfg.get_value("Splash", "duration", 2.0))
	
	var shortcuts: Dictionary = {
		"new_list": load("res://shortcuts/new_list_shortcut.tres"),
		"new_alt_list": load("res://shortcuts/new_alt_list_shortcut.tres"),
		"save_list": load("res://shortcuts/save_list_shortcut.tres"),
		"save_list_as": load("res://shortcuts/save_list_as_shortcut.tres"),
		"open_list": load("res://shortcuts/open_list_shortcut.tres"),
		"add_template": load("res://shortcuts/add_template.tres"),
		"import_text": load("res://shortcuts/import_from_text_shortcut.tres"),
		"quit": load("res://shortcuts/quit_shortcut.tres"),
		"about": load("res://shortcuts/about_shortcut.tres"),
		}
	
	var result: Dictionary = {
		"project_index": idx,
		"project_backup": backup,
		"restored_project": restored,
		"shortcuts": shortcuts,
		"splash_time": splash_time,
	}
	_startup_data_loaded.emit.call_deferred(result)


func _on_files_dropped(files: PackedStringArray) -> void:
	if 1 < files.size() or tab_bar.current_tab != 0:
		return
	
	tagger_container.set_image_from_path(files[0])


func _on_tool_tag_requested() -> void:
	var tags: Array[String] = []
	var tags_dict: Dictionary[String, int] = {}
	
	tags_dict.merge(tagger_container.shared_list.get_list_tags())
	
	for list_id in tagger_container.lists:
		tags_dict.merge(tagger_container.lists[list_id].get_list_tags())
	
	tags.assign(tags_dict.keys())
	tools_panel.submit_tags(tags)


func save_current_project() -> void:
	var texture: Texture2D = tagger_container.get_project_thumbnail_image()
	
	if texture != null:
		loaded_project.set_project_thumbnail(texture.get_image())
	else:
		loaded_project.set_project_thumbnail(null)
	
	var shared: ProjectList = loaded_project.shared_list

	shared.clear_tags()
	for tag in tagger_container.shared_list.get_tags_order():
		shared.add_tag_to_list(tag)
	
	for suggestion in tagger_container.shared_list.get_list_suggestions():
		shared.add_tag_to_suggestions(suggestion)
	
	var group_data: Dictionary = tagger_container.get_groups_data()
	for group_id in group_data:
		var data: Dictionary = group_data[group_id]
		shared.add_group_suggestions(
				group_id,
				data["title"],
				data["tags"])
	
	var old_file: String = tagger_container.shared_list.origin_path
	var new_path: String = tagger_container.shared_list.image_path
	if new_path != old_file:
		var type: String = tagger_container.shared_list.image_type
		
		if FileAccess.file_exists(old_file):
			OS.move_to_trash(old_file)
		
		if type == "gif":
			shared.append_animation(new_path)
		elif type == "img":
			var t: ImageTexture = tagger_container.shared_list.image
			shared.save_list_image(t.get_image())
			
		elif type.is_empty():
			shared.save_list_image(null)
	
	for list_id in tagger_container.lists:
		var source: RefCounted = tagger_container.lists[list_id]
		var target: ProjectList = null
		if loaded_project.lists.has(list_id):
			target = loaded_project.get_list(list_id)
			target.clear_tags()
		else:
			target = loaded_project.new_list(list_id)
		
		for tag in source.get_tags_order():
			target.add_tag_to_list(tag)
		
		for s in source.get_list_suggestions():
			target.add_tag_to_suggestions(s)
		
		if source.origin_path != source.image_path:
			var type: String = source.image_type
			if type.is_empty():
				target.save_list_image(null)
			elif type == "img":
				var tex: ImageTexture = source.image
				target.save_list_image(tex.get_image())
			elif type == "gif":
				target.append_animation(source.image_path)
	
	for existing_list in loaded_project.lists:
		if not tagger_container.lists.has(existing_list):
			loaded_project.erase_list(existing_list)
	
	loaded_project.save()
	project_index.set_project_last_update(
			current_project_uuid,
			int(Time.get_unix_time_from_system()))
	project_index.set_project_title(current_project_uuid, current_title)
	project_index.set_project_description(current_project_uuid, current_description)
	project_index.save()
	set_save_required(false)


func _on_backup_timer_changed(minutes: int) -> void:
	if minutes <= 0:
		if not backup_timer.is_stopped():
			backup_timer.stop()
	else:
		backup_timer.wait_time = float(minutes) * 60.0
		if _save_required:
			if backup_timer.is_stopped():
				backup_timer.start()
			else:
				if float(minutes) * 60.0 < backup_timer.time_left:
					backup_timer.stop()
					backup_timer.start()


func _on_backup_timer_timeout() -> void:
	if not _backup_required:
		return
	
	var main_tags: Array[String] = []
	main_tags.assign(
			tagger_container.shared_list.get_list_tags().keys())
	
	project_backup.main_list = main_tags
	
	project_backup.lists.clear()
	for list_id in tagger_container.lists:
		var tags: Array[String] = []
		tags.assign(
				tagger_container.lists[list_id].get_list_tags().keys())
		project_backup.lists[list_id] = tags
	
	project_backup.project_uuid = loaded_project._uuid
	
	project_backup.backup_data()


func _list_changed() -> void:
	if not _save_required:
		set_save_required(true)
	if not _backup_required:
		_backup_required = true
	if 0 < TagIt.settings.backup_frequency and backup_timer.is_stopped():
		backup_timer.start()


func _on_sort_submenu_id_selected(id: int) -> void:
	match id:
		0:
			sort_tags_alphabetical()
		1:
			sort_tags_category()
		2: # Sort custom
			sort_tags_custom()
		3: # Setup sort custom
			show_custom_sorting_window()


func show_custom_sorting_window() -> void:
	tagger_container.show_custom_sorting_window()


func sort_tags_custom() -> void:
	tagger_container.sort_tags_custom()


func _on_news_closed() -> void:
	_block_events = false


func set_save_required(is_required: bool, suffix_change: bool = true) -> void:
	_save_required = is_required
	if suffix_change:
		var window := get_window()
		if is_required:
			if not window.title.ends_with("*"):
				window.title += "*"
		else:
			if window.title.ends_with("*"):
				window.title = window.title.trim_suffix("*")


func on_import_button_id_pressed(id: int) -> void:
	var new_file_dialog := FileDialog.new()
	new_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	new_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	new_file_dialog.add_filter("*.json", "JSON Files")
	new_file_dialog.use_native_dialog = true
	new_file_dialog.file_selected.connect(on_file_selected.bind(id == 1,  new_file_dialog))
	new_file_dialog.canceled.connect(on_export_dialog_cancelled.bind(new_file_dialog))
	add_child(new_file_dialog)
	new_file_dialog.show()


func on_export_button_id_pressed(id: int) -> void:
	match id:
		0: # Export tags
			on_export_tags_pressed()
		1: # Export All
			on_tags_exported(TagIt.get_all_tag_ids(true))


func on_file_selected(file_path: String, overwrite: bool, file_dialog: FileDialog) -> void:
	var json := JSON.new()
	var file_string: String = FileAccess.get_file_as_string(file_path)
	
	file_dialog.queue_free()
	
	if file_string.is_empty():
		TagIt.log_message(
				"The file couldn't be loaded.",
				DataManager.LogLevel.ERROR)
		notify_import(false, false)
		return
	
	if json.parse(file_string) != OK:
		TagIt.log_message(
				str(
						"There was an error while trying to parse tag data on line ",
						json.get_error_line(),
						".\nError: ",
						json.get_error_message()),
				DataManager.LogLevel.ERROR)
		notify_import(false, false)
		return
	
	if typeof(json.data) != TYPE_DICTIONARY:
		TagIt.log_message(
				"The data structure in the provided JSON couldn't be loaded.",
				DataManager.LogLevel.ERROR)
		notify_import(false, false)
		return
		
	var data: Dictionary = json.data.duplicate()

	if not json.data.has("type"):
		TagIt.log_message(
				"[JSON PARSER] JSON missing type.",
				DataManager.LogLevel.ERROR)
		notify_import(false, false)
		return
	
	if data["type"] == 0:
		if not data.has_all(["aliases", "category", "group", "group_desc", "group_suggestions", "is_valid", "name", "parents", "priority", "suggestions", "tooltip", "type", "wiki"]):
			TagIt.log_message("[JSON PARSER] JSON data is a dictionary but is missing some keys.", TagIt.LogLevel.ERROR)
			notify_import(false, false)
			return
	
		if not typeof(data["category"]) == TYPE_DICTIONARY or not data["category"].has_all(["category_color", "category_icon", "description", "icon_name", "name"]):
			TagIt.log_message("[JSON PARSER] JSON data category is missing some data.", TagIt.LogLevel.ERROR)
			notify_import(false, false)
			return
		
		json_tag_to_db(data, overwrite)
		
	elif data["type"] == 1:
		if not data.has_all(["categories", "groups", "icons", "tags", "type"]):
			TagIt.log_message("[JSON PARSER] JSON data is a dictionary but is missing some keys.", TagIt.LogLevel.ERROR)
			notify_import(false, false)
			return
		json_group_to_db(data, overwrite)


func on_export_tags_pressed() -> void:
	get_viewport().gui_release_focus()
	selector = TAG_EXPORTER.instantiate()
	selector.export_tags_pressed.connect(on_tags_exported)
	selector.export_tags_cancelled.connect(on_tags_export_cancelled)
	add_child(selector)


func on_tags_export_cancelled() -> void:
	selector.visible = false
	selector.queue_free()
	selector = null


func on_tags_exported(tag_ids: Array[int]) -> void:
	var new_file_dialog := FileDialog.new()
	new_file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	new_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	new_file_dialog.add_filter("*.json", "JSON Files")
	new_file_dialog.use_native_dialog = true
	new_file_dialog.file_selected.connect(on_export_tags_path_selected.bind(tag_ids, new_file_dialog))
	new_file_dialog.canceled.connect(on_export_dialog_cancelled.bind(new_file_dialog))
	add_child(new_file_dialog)
	
	if selector != null:
		selector.visible = false
		selector.queue_free()
		selector = null
	
	new_file_dialog.show()


func on_export_tags_path_selected(path: String, tag_ids: Array[int], file_dialog: FileDialog) -> void:
	db_group_to_json(tag_ids, path)
	file_dialog.queue_free()


func on_export_dialog_cancelled(file_dialog: FileDialog) -> void:
	file_dialog.queue_free()


func sort_tags_alphabetical() -> void:
	if _sorting_displayed:
		return
	tagger_container.sort_tags_alphabetical()


func sort_tags_category() -> void:
	if _sorting_displayed:
		return
	tagger_container.sort_tags_category()


func _on_create_alt_list_pressed() -> void:
	if tagger_container.lists.is_empty() and 0 < tagger_container.shared_list.tag_count():
		if tab_bar.current_tab != 0:
			tab_bar.current_tab = 0
			on_tab_changed(0)
		new_alt_list_btn.disabled = true
		await tagger_container.launch_alt_wizard()
		new_alt_list_btn.disabled = false
	else:
		_prompt_alt_list()


func _prompt_alt_list(switch_on_create: bool = true) -> void:
	var line_confirm: = preload("res://scenes/dialogs/line_confirmation_dialog.gd").new()
	line_confirm.line_placeholder_text = "List ID"
	line_confirm.use_blacklist = true
	line_confirm.error_line_blacklist_word_msg = "ID already used"
	line_confirm.exclusive = true
	line_confirm.allow_empty = false
	
	for list_id in tagger_container.lists:
		line_confirm.text_blacklist.append(list_id)
	
	add_child(line_confirm)
	line_confirm.popup_centered()
	line_confirm.grab_text_focus()
	
	new_alt_list_btn.disabled = true
	var result: Array = await line_confirm.dialog_finished
	line_confirm.queue_free()
	new_alt_list_btn.disabled = false
	if not result[0]:
		return
	
	var id: String = result[1]
	if tagger_container.create_tag_list_with_undo(id):
		tagger_container.load_tag_list(id, switch_on_create)


func instantiate_save_selector(as_copy: bool = false) -> void:
	get_viewport().gui_release_focus()
	var texture: Texture2D = tagger_container.get_project_thumbnail_image()
	backup_timer.paused = true
	_saving = true
	selector = PROJECT_SAVE.instantiate()
	var table: ProjectSaveOverlay = selector
	add_child(table)
	await table.open(
		current_title,
		current_description,
		texture)
	
	var result: Array = await table.project_finished
	await table.close(result[0], false)
	
	table.queue_free()
	backup_timer.paused = false
	_saving = false
	selector = null
	
	if not result[0]:
		return
	
	var new_title: String = result[1]
	var new_description: String = result[2]
	
	loaded_project.title = new_title
	loaded_project.description = new_description
	
	if current_project_uuid.is_empty() or as_copy:
		loaded_project._uuid = UUID.generate_new()
		project_index.create_from_project(loaded_project)
		project_index.save()
	
	if TagIt.verbose:
		TagIt.log_silent(
				"[TagIt] Saving project with UUID: " + current_project_uuid,
				DataManager.LogLevel.INFO)
	
	save_current_project()
	
	set_save_required(false, false)
	get_window().title = "TagIt - " + new_title


func instance_project_loader_selector() -> void:
	if _save_required:
		_block_events = true
		backup_timer.paused = true
		var save_confirmation := preload("res://scenes/dialogs/unsaved_confirmation_dialog.gd").new()
		add_child(save_confirmation)
		save_confirmation.show()
		var save_result: int = await save_confirmation.dialog_finished
		save_confirmation.queue_free()
		backup_timer.paused = false
		_block_events = false
		
		if save_result == 2:# Cancel
			return
		elif save_result == 0: # Save selected. Show Saving and wait for dialog
			if not loaded_project._uuid.is_empty():
				save_current_project()
			else:
				_saving = true
				var texture: Texture2D = tagger_container.get_project_thumbnail_image()
				var table: ProjectSaveOverlay = PROJECT_SAVE.instantiate()
				selector = table
				add_child(table)
				await table.open(
					current_title,
					current_description,
					texture)
				
				var saver_result: Array = await table.project_finished
				await table.close(saver_result[0], false)
				
				table.queue_free()
				backup_timer.paused = false
				_saving = false
				selector = null
				if not saver_result[0]:
					return
				
				var new_title: String = saver_result[1]
				var new_description: String = saver_result[2]
				
				loaded_project.title = new_title
				loaded_project.description = new_description
				
				if current_project_uuid.is_empty():
					loaded_project._uuid = UUID.generate_new()
					project_index.create_from_project(loaded_project)
					project_index.save()
				
				if TagIt.verbose:
					TagIt.log_silent(
							"[TagIt] Saving project with UUID: " + current_project_uuid,
							DataManager.LogLevel.INFO)
				
				save_current_project()
	
	get_viewport().gui_release_focus()
	var card_table: CardDeckTable = CARD_DECK.instantiate()
	selector = card_table
	backup_timer.paused = true
	add_child(card_table)
	
	card_table.project_erase_requested.connect(on_selector_project_deleted)
	
	for project in project_index.get_project_ids():
		var data: Dictionary = project_index.get_display_card_data(project)
		if data.is_empty():
			continue
		
		card_table.spawn_card(
			project,
			data["title"],
			data["description"],
			data["thumbnail"])
	
	await card_table.open()
	var result: Array = await card_table.project_load_requested
	var project: String = result[0]
	if project.is_empty():
		await card_table.finish_open_transition(result[1])
		card_table.queue_free()
		selector = null
		backup_timer.paused = false
		return
	
	if TagIt.verbose:
		TagIt.log_silent(
				"[TagIt] Opening project with UUID: " + project,
				DataManager.LogLevel.INFO)
	
	var project_data: TagItProject = project_index.get_project_data(project)
	tagger_container.load_project(project_data)
	loaded_project = project_data
	
	get_window().title = "TagIt - " + project_data.title
	set_save_required(false, false)
	
	await card_table.finish_open_transition(result[1])
	card_table.queue_free()
	selector = null
	backup_timer.paused = false


func instantiate_text_loader() -> void:
	get_viewport().gui_release_focus()
	selector = TEXT_LOADER.instantiate()
	selector.tags_split.connect(on_split_tags)
	selector.split_cancelled.connect(on_split_cancelled)
	add_child(selector)
	selector.focus_main()


func on_split_cancelled() -> void:
	selector.visible = false
	selector.queue_free()
	selector = null


func on_split_tags(tags: PackedStringArray) -> void:
	tagger_container.add_tags_from_action("Add Tags from Text", tags)
	selector.visible = false
	selector.queue_free()
	selector = null


func instance_preset_selector() -> void:
	get_viewport().gui_release_focus()
	var templates := TemplateResource.get_templates()
	var table: CardDeckTable = CARD_DECK.instantiate()
	selector = table
	add_child(table)
	table.project_erase_requested.connect(on_selector_template_erased)
	for template_uid in templates.get_template_uuids():
		var template: TagItTemplate = templates.get_template(template_uid)
		var texture: ImageTexture = template.get_thumbnail()
		table.spawn_card(
				template_uid,
				template.title,
				template.description,
				texture)
	
	await table.open()
	var result: Array = await table.project_load_requested
	var template_uid: String = result[0]
	if template_uid.is_empty():
		await table.finish_open_transition(result[1])
		table.queue_free()
		selector = null
		return
	
	var template_data: = templates.get_template(template_uid)
	tagger_container.load_template(template_data)
	await table.finish_open_transition(result[1])
	table.queue_free()
	selector = null


func instantiate_wizard() -> void:
	get_viewport().gui_release_focus()
	var res: Resource = tagger_container.get_current_list_image()
	var wizard: TagItWizard = preload("res://scenes/wizard.tscn").instantiate()
	selector = wizard
	add_child(wizard)
	
	wizard.focus_main()
	wizard.set_project_texture(res)
	
	var result: Array = await wizard.wizard_finished
	wizard.queue_free()
	selector = null
	
	if not result[0]:
		return
	
	tagger_container.add_tags_from_action("Add Wizard Tags", result[1])


func instantiate_blacklist() -> void:
	get_viewport().gui_release_focus()
	selector = SUGGENSTION_BLACKLIST.instantiate()
	selector.suggestion_blacklist = tagger_container._suggestion_blacklist
	selector.group_blacklist = tagger_container._group_blacklist
	selector.blacklist_submitted.connect(on_new_blacklist)
	selector.blacklist_cancelled.connect(on_blacklist_cancelled)
	add_child(selector)


func on_blacklist_cancelled() -> void:
	selector.visible = false
	selector.queue_free()
	selector = null


func on_new_blacklist() -> void:
	selector.visible = false
	selector.queue_free()
	selector = null
	_list_changed()


func on_menu_button_id_selected(id: int) -> void:
	match id:
		0: # New List
			if _block_events:
				return
			if _save_required:
				backup_timer.paused = true
				var save_confirmation := preload("res://scenes/dialogs/unsaved_confirmation_dialog.gd").new()
				add_child(save_confirmation)
				save_confirmation.show()
				var result: int = await save_confirmation.dialog_finished
				if result == 0: # Save selected. Show Saving and wait for dialog
					if not loaded_project._uuid.is_empty():
						save_current_project()
					else:
						if selector != null:
							TagIt.log_message(
								"[ERROR] Loading tried to save but selector is in memory.",
								TagIt.LogLevel.ERROR)
							save_confirmation.queue_free()
							backup_timer.paused = false
							return
						
						instantiate_save_selector()
						
						await selector.outro_finished
						
						if _save_required: # Save was cancelled
							save_confirmation.queue_free()
							backup_timer.paused = false
							return
				elif result == 2: # Cancel
					save_confirmation.queue_free()
					backup_timer.paused = false
					return
				save_confirmation.queue_free()
			new_list()
		1: # Save:
			if _block_events:
				return
			
			if loaded_project == null:
				loaded_project = TagItProject.new()
			
			if not loaded_project._uuid.is_empty():
				save_current_project()
			else:
				if selector != null:
					TagIt.log_message(
						"[ERROR] Loading tried to save but selector is in memory.",
						TagIt.LogLevel.ERROR)
					return
				
				instantiate_save_selector()
		2: # Load List
			if _block_events:
				return
			if selector != null:
				TagIt.log_message(
					"[ERROR] Loading tried to open but selector is in memory.",
					TagIt.LogLevel.ERROR)
				return
			instance_project_loader_selector()
		4: # Sort Alphabetical
			return
		7: # Suggestion Blacklist
			if _block_events:
				return
			instantiate_blacklist()
		8: # Wizard
			if _block_events:
				return
			instantiate_wizard()
		9: # Load Preset
			if _block_events:
				return
			instance_preset_selector()
		10: # From Text
			if _block_events:
				return
			instantiate_text_loader()
		11: # Quit
			get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		14: # New Alt List
			if _block_events:
				return
			_on_create_alt_list_pressed()
		16: # Save as
			if _block_events:
				return
			if selector != null:
				TagIt.log_message(
					"[ERROR] Loading tried to save but selector is in memory.",
					TagIt.LogLevel.ERROR)
				return
			instantiate_save_selector(true)
		17: # Change Prio
			if prio_list_node != null:
				return
			tagger_container._on_open_prioritizer_pressed()


func on_help_id_pressed(id: int) -> void:
	match id:
		0:
			if _help_pressed or _block_events:
				return
			
			get_tree().paused = true
			_help_pressed = true
			_block_events = true
			var new_help := ABOUT_WINDOW.instantiate()
			add_child(new_help)
			await new_help.close_pressed
			new_help.visible = false
			new_help.queue_free()
			_help_pressed = false
			_block_events = false
			get_tree().paused = false
		1:
			if _block_events:
				return
			
			get_tree().paused = true
			_block_events = true
			project_index.rebuild_index()
			var finished_dialog := preload("res://scenes/dialogs/message_accept_dialog.gd").new()
			finished_dialog.title = "Success!"
			finished_dialog.message = "Project Index Rebuilt"
			add_child(finished_dialog)
			finished_dialog.show()
			await finished_dialog.dialog_finished
			finished_dialog.queue_free()
			_block_events = false
			get_tree().paused = false
			


func new_list() -> void:
	loaded_project = TagItProject.new()
	tagger_container.clear()
	set_save_required(false, false)
	_backup_required = false
	get_window().title = "TagIt - New Project"
	if not backup_timer.is_stopped():
		backup_timer.stop()


func on_selector_project_deleted(project_uuid: String, card: TagItProjectCard) -> void:
	if TagIt.verbose:
		TagIt.log_silent(
				"[TagIt] Deleting project with UUID: " + project_uuid,
				DataManager.LogLevel.INFO)
	
	project_index.delete_project(project_uuid)
	project_index.save()
	await get_tree().process_frame
	
	if loaded_project._uuid == project_uuid:
		loaded_project._uuid = ""
		set_save_required(true)
	
	if selector is CardDeckTable:
		await selector.erase_card(card)


func on_selector_template_erased(template_uuid: String, card: TagItProjectCard) -> void:
	tools_panel.on_template_deleted(template_uuid)
	var templates := TemplateResource.get_templates()
	templates.erase_template(template_uuid)
	templates.save()
	await get_tree().process_frame
	if selector is CardDeckTable:
		await selector.erase_card(card)


func _on_search_in_wiki_pressed(tag: String) -> void:
	if wiki_panel.search_available():
		tab_bar.current_tab = 1
		wiki_panel.search_for_tag(tag)


func on_tag_updated(tag_id: int) -> void:
	var tag_data := TagIt.get_tag_data(tag_id)
	var categories := TagIt.get_category_data(tag_data["category"])
	var group_name: String = TagIt.get_tag_group_data(tag_data["group"])["name"] if 0 < tag_data["group"] else ""
	
	tag_search_container.update_table_tag(
		tag_id,
		tag_data["tag"],
		categories["name"],
		tag_data["category"],
		str(tag_data["priority"]),
		group_name,
		tag_data["group"],
		tag_data["is_valid"])


func on_new_tag_pressed() -> void:
	var new_tag_dialog := NEW_TAG_DIALOG.instantiate()
	add_child(new_tag_dialog)
	new_tag_dialog.show()
	new_tag_dialog.focus_first()
	
	var dialog_response: Array = await new_tag_dialog.creation_finished
	
	if dialog_response[0]:
		if TagIt.has_tag(dialog_response[1]) and TagIt.has_data(TagIt.get_tag_id(dialog_response[1])):
			load_and_select_tag(TagIt.get_tag_id(dialog_response[1]))
		else:
			create_tag(dialog_response[1])
	
	new_tag_dialog.queue_free()


func create_tag(tag_name: String) -> void:
	TagIt.create_tag(tag_name, 1, "", 0)
	var tag_id: int = TagIt.get_tag_id(tag_name)
	load_and_select_tag(tag_id)
	open_tag_editor(tag_id)


func on_search_text_submitted(search: String) -> void:
	var clean_search: String = search.strip_edges()
	all_tags_tree.clear_tags()
	if clean_search.is_empty():
		tag_search_container.set_search_results(Array([], TYPE_INT, &"", null))
		return
	
	var search_mode: int = TagIt.SearchMode.EXACT
	
	if clean_search == DataManager.SEARCH_WILDCARD:
		search_mode = TagIt.SearchMode.WILDCARD
	else:
		if clean_search.begins_with(DataManager.SEARCH_WILDCARD):
			search_mode += 1
			clean_search = clean_search.trim_prefix(DataManager.SEARCH_WILDCARD)
	
		if clean_search.ends_with(DataManager.SEARCH_WILDCARD):
			search_mode += 2
			clean_search = clean_search.trim_suffix(DataManager.SEARCH_WILDCARD)
	
	var results: Array[int] = TagIt.search_tag_ids(clean_search, search_mode, true)
	tag_search_container.set_search_results(results)


func append_search(tag_name: String, tag_id: int = 0) -> void:
	var id: int = tag_id if 0 < tag_id else TagIt.get_tag_id(tag_name)
	
	var tag_data := TagIt.get_tag_data(id)
	
	tag_search_container.add_tag_to_table(
			id,
			tag_data["tag"],
			tag_data["category"],
			tag_data["priority"],
			tag_data["group"],
			tag_data["is_valid"])


func load_and_select_tag(tag_id: int) -> void:
	all_tags_search_ln_edt.text = TagIt.get_tag_name(tag_id) 
	all_tags_tree.clear_tags()
	append_search("", tag_id)
	all_tags_tree.select_tag(0)


func open_tag_editor(tag_id: int) -> void:
	if 0 < tag_id:
		tag_editor.load_tag(tag_id)
	
	tag_editor.visible = true
	tag_searcher.visible = false


func close_tag_editor() -> void:
	tag_editor.visible = false
	tag_searcher.visible = true
	
	tag_editor.clear_all()


func hide_all_sections() -> void:
	tagger_container.visible = false
	wiki_panel.visible = false
	tags_panel.visible = false
	tools_panel.visible = false
	settings_panel.visible = false


func on_tab_changed(tab:int) -> void:
	hide_all_sections()
	
	match tab:
		0:
			tagger_container.visible = true
		1:
			wiki_panel.visible = true
		2:
			tags_panel.visible = true
		3:
			tools_panel.visible = true
		4:
			settings_panel.visible = true


func generate_icon_range() -> void:
	icon_range.clear()
	for id in TagIt.icons.keys():
		icon_range.append(int(id))
	
	icon_range.sort()


func on_dialog_cancel_free(dialog: AcceptDialog) -> void:
	dialog.queue_free()


func on_cancelled(dialog: FileDialog) -> void:
	dialog.queue_free()


func on_edit_tag_pressed(tag_id: int) -> void:
	open_tag_editor(tag_id)


func on_export_tag_pressed(tag_id: int) -> void:
	var new_dialog := FileDialog.new()
	add_child(new_dialog)
	new_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	new_dialog.add_filter("*.json", "JSON File")
	new_dialog.access = FileDialog.ACCESS_FILESYSTEM
	new_dialog.use_native_dialog = true
	new_dialog.file_selected.connect(on_export_success.bind(tag_id, new_dialog))
	new_dialog.canceled.connect(on_dialog_cancel_free.bind(new_dialog))
	new_dialog.show()


func on_delete_tag_pressed(tag_id: int) -> void:
	TagIt.delete_tag_data(tag_id)


# These need testing. A lot.
func on_export_success(path: String, tag_id: int, dialog: FileDialog) -> void:
	db_tag_to_json(tag_id, path)
	dialog.queue_free()


func json_tag_to_db(data: Dictionary, overwrite: bool = false) -> void:
	var clean_name: String = data["name"].strip_edges().to_lower()
	
	if clean_name.is_empty():
		TagIt.log_message(
				"[JSON PARSER] JSON data doesn't have a tag name.",
				DataManager.LogLevel.ERROR)
		notify_import(false, false)
		return
	
	var icon_id: int = 0
	var cat_id: int = 0
	var group_id: int = 0
	var group_sugg_data: Dictionary = TagIt.get_tag_groups()
	var category_data: Dictionary = TagIt.get_categories()
	
	for icon in TagIt.icons.keys():
		if Strings.nocasecmp_equal(TagIt.icons[icon]["name"], data["category"]["icon_name"]):
			icon_id = icon
			break
	
	for category_id in category_data:
		if Strings.nocasecmp_equal(category_data[category_id]["name"], data["category"]["name"]):
			cat_id = category_id
			break
	
	for group in group_sugg_data:
		if Strings.nocasecmp_equal(group["name"], data["group"]):
			group_id = group["id"]
			break
	
	if 0 == icon_id:
		var new_img := Image.new()
		new_img.load_webp_from_buffer(PackedByteArray(data["category"]["category_icon"]))
		icon_id = TagIt.save_icon(data["category"]["icon_name"], new_img)
	
	if cat_id == 0:
		cat_id = TagIt.create_category(data["category"]["name"], data["category"]["description"])
		TagIt.set_category_icon_color(
				cat_id,
				data["category"]["category_color"] if Color.html_is_valid(data["category"]["category_color"]) else "ffffff")
		TagIt.set_category_icon(cat_id, icon_id)
	
	if group_id == 0 and not data["group"].is_empty():
		group_id = TagIt.create_tag_group(data["group"], data["group_desc"])
		group_sugg_data[group_id] = {"name": data["group"], "description": data["group_desc"]}
	
	if TagIt.has_tag(clean_name) and TagIt.has_tag_data(clean_name):
		if overwrite:
			var tag_id: int = TagIt.get_tag_id(clean_name)
			TagIt.update_tag_data(
					tag_id,
					{
						"category_id": cat_id,
						"group_id": group_id,
						"description": data["wiki"],
						"tooltip": data["tooltip"],
						"priority": data["priority"]
					})
			TagIt.remove_aliases_to(tag_id)
			if not data["aliases"].is_empty():
				TagIt.add_aliases(data["aliases"], clean_name)
			TagIt.remove_all_parents_from(tag_id)
			if not data["parents"].is_empty():
				TagIt.add_parents(tag_id, Array(data["parents"], TYPE_STRING, &"", null))
			TagIt.remove_all_group_suggestions(tag_id)
			var _new_suggestions: Array[int] = []
			
			for group_sugg_text in data["group_suggestions"]:
				for grp_id in group_sugg_data:
					if Strings.nocasecmp_equal(group_sugg_text, group_sugg_data[grp_id]["name"]):
						_new_suggestions.append(grp_id)
			if not _new_suggestions.is_empty():
				TagIt.add_group_suggestions(tag_id, _new_suggestions)
		else:
			TagIt.log_message(
					"[TagIt] Tag \"" + clean_name + "\" already in DB. Skipping.",
					TagIt.LogLevel.INFO)
		notify_import()
		return

	TagIt.create_tag(
			clean_name,
			cat_id,
			data["wiki"],
			group_id,
			data["tooltip"])
	
	var new_tag_id: int = TagIt.get_tag_id(clean_name)
	
	if not data["aliases"].is_empty():
		TagIt.add_aliases(data["aliases"], clean_name)
	
	if not data["parents"].is_empty():
		TagIt.add_parents(new_tag_id, data["parents"])
	if not data["suggestions"].is_empty():
		TagIt.add_suggestions(new_tag_id, data["suggestions"])
	TagIt.set_tag_priority(new_tag_id, data["priority"])
	TagIt.set_tag_valid(new_tag_id, data["is_valid"])
	
	var _new_tag_suggestions: Array[int] = []
	for group_sugg_text in data["group_suggestions"]:
		for grp_id in group_sugg_data:
			if Strings.nocasecmp_equal(group_sugg_text, group_sugg_data[grp_id]["name"]):
				_new_tag_suggestions.append(grp_id)
	if not _new_tag_suggestions.is_empty():
		TagIt.add_group_suggestions(new_tag_id, _new_tag_suggestions)
	
	notify_import()


func notify_import(multiple: bool = false, success: bool = true) -> void:
	var message := preload("res://scenes/dialogs/message_confirmation_dialog.gd").new()
	message.title = "Finished"
	if success:
		message.message = "Tags Imported" if multiple else "Tag Imported"
	else:
		message.message = "Failed to import tags" if multiple else "Failed to import tag"
	add_child(message)
	message.show()
	await message.dialog_finished
	message.queue_free()


func json_group_to_db(json_result: Dictionary, overwrite: bool = false) -> void:
	var cats_data := TagIt.get_categories()
	var groups_data := TagIt.get_tag_groups() # id: Dict
	
	var all_icons: Dictionary = {} # name: -> ID
	var all_cats: Dictionary = {}
	var all_groups: Dictionary = {} # name.to_lower() -> ID
	
	var json_icons: Dictionary = {} # idx -> ID
	var json_cats: Dictionary = {}
	var json_groups: Dictionary = {}
	
	for icon_id in TagIt.icons:
		all_icons[TagIt.icons[icon_id]["name"].to_lower()] = icon_id
	for cat in cats_data:
		all_cats[cats_data[cat]["name"].to_lower()] = cat
	for group_id in groups_data:
		all_groups[groups_data[group_id]["name"].to_lower()] = group_id
	
	var icon_idx: int = -1
	for icon_dict in json_result["icons"]:
		icon_idx += 1
		
		if typeof(icon_dict) != TYPE_DICTIONARY:
			continue
		
		var has_icon: bool = false
		for i_name in all_icons.keys():
			if Strings.nocasecmp_equal(i_name, icon_dict["name"]):
				has_icon = true
				json_icons[icon_idx] = all_icons[i_name]
				break
		
		if has_icon:
			continue
		
		var image_data: Image = Image.new()
		if image_data.load_webp_from_buffer(icon_dict["bits"]) == OK:
			json_icons[icon_idx] = TagIt.save_icon(icon_dict["name"], image_data)
	
	var cat_idx: int = -1
	for category_dict: Dictionary in json_result["categories"]:
		cat_idx += 1
		if not typeof(category_dict) == TYPE_DICTIONARY or not category_dict.has_all(["name", "color", "icon", "description"]):
			TagIt.log_message("[JSON PARSER] Category with index " + str(cat_idx) + " is missing data.", TagIt.LogLevel.ERROR)
			continue
		
		var id_found: bool = false
		for cat_name in all_cats.keys():
			if Strings.nocasecmp_equal(cat_name, category_dict["name"]):
				id_found = true
				json_cats[cat_idx] = all_cats[cat_name]
				break
		
		if id_found:
			continue
		
		var category_id: int = TagIt.create_category(category_dict["name"], category_dict["description"])
		var valid_color: String = category_dict["color"] if Color.html_is_valid(category_dict["color"]) else "ffffff"
		json_cats[cat_idx] = category_id
		
		TagIt.set_category_icon_color(category_id, valid_color)
		
		if json_icons.has(int(category_dict["icon"])):
			TagIt.set_category_icon(category_id, json_icons[int(category_dict["icon"])])
	
	var group_idx: int = -1
	for group_dict in json_result["groups"]:
		group_idx += 1
		
		if typeof(group_dict) != TYPE_DICTIONARY or not group_dict.has_all(["name", "description"]):
			TagIt.log_message("[JSON PARSER] Group with index " + str(group_idx) + " is missing some data.", TagIt.LogLevel.ERROR)
			continue # Skipping incomplete dictionaries.
		
		var group_id: int = 0
		var has_group: bool = false
		for group_name in all_groups:
			if Strings.nocasecmp_equal(group_name, group_dict["name"]):
				has_group = true
				json_groups[group_idx] = all_groups[group_name]
				break
		
		if has_group:
			continue
		
		group_id = TagIt.create_tag_group(group_dict["name"], group_dict["description"])
		all_groups[group_dict["name"].to_lower()] = group_id #{"name": group_dict["name"], "description": group_dict["description"]}
		json_groups[group_idx] = group_id
	
	var empty_tags: Dictionary = {}
	for empty_entry in json_result["tags"]:
		for empty_parent:String in empty_entry["parents"]:
			if empty_parent.is_empty() or TagIt.has_tag(empty_parent):
				continue
			var key: String = empty_parent.left(1)
			if not empty_tags.has(key):
				empty_tags[key] = Array([], TYPE_STRING, &"", null)
			if Arrays.binary_search(empty_tags[key], empty_parent) == -1:
				Arrays.insert_sorted_asc(empty_tags[key], empty_parent)
		
		for empty_suggestion:String in empty_entry["suggestions"]:
			if empty_suggestion.is_empty() or TagIt.has_tag(empty_suggestion):
				continue
			var key: String = empty_suggestion.left(1)
			if not empty_tags.has(key):
				empty_tags[key] = Array([], TYPE_STRING, &"", null)
			if Arrays.binary_search(empty_tags[key], empty_suggestion) == -1:
				Arrays.insert_sorted_asc(empty_tags[key], empty_suggestion)
		
		for empty_alias:String in empty_entry["aliases"]:
			if empty_alias.is_empty() or TagIt.has_tag(empty_alias):
				continue
			var key: String = empty_alias.left(1)
			if not empty_tags.has(key):
				empty_tags[key] = Array([], TYPE_STRING, &"", null)
			if Arrays.binary_search(empty_tags[key], empty_alias) == -1:
				Arrays.insert_sorted_asc(empty_tags[key], empty_alias)
	
	var new_tags: Array[String] = []
	for entry_key in empty_tags:
		new_tags.append_array(empty_tags[entry_key])
	
	if not new_tags.is_empty():
		TagIt.create_empty_tags(new_tags)
	
	var tag_idx: int = -1
	for tag:Dictionary in json_result["tags"]:
		if typeof(tag) != TYPE_DICTIONARY or not tag.has_all(["name", "priority", "is_valid", "category", "wiki", "tooltip", "group", "aliases", "parents", "suggestions", "group_suggestions"]):
			TagIt.log_message("[JSON PARSER] Tag with index " + str(tag_idx) + " is missing some data.", TagIt.LogLevel.ERROR)
			continue # Skipping incomplete dictionaries.
		
		var clean_tag: String = tag["name"].strip_edges().to_lower()
		var group_id: int = 0 if not json_groups.has(int(tag["group"])) else json_groups[int(tag["group"])]
		var cat_id: int = 1 if not json_cats.has(int(tag["category"])) else json_cats[int(tag["category"])]
		
		if TagIt.has_tag(clean_tag) and TagIt.has_tag_data(clean_tag):
			if overwrite:
				var _tag_id: int = TagIt.get_tag_id(clean_tag)
				TagIt.update_tag(_tag_id, {"is_valid": tag["is_valid"]})
				@warning_ignore("incompatible_ternary")
				TagIt.update_tag_data(
					_tag_id,
					{
						"group_id": group_id if 0 < group_id else null,
						"description": tag["wiki"],
						"tooltip": tag["tooltip"],
						"priority": tag["priority"],
						"category_id": cat_id
					})
				
				TagIt.remove_aliases_to(_tag_id)
				TagIt.remove_all_parents_from(_tag_id)
				TagIt.remove_all_group_suggestions(_tag_id)
				TagIt.remove_all_suggestions(_tag_id)
			else:
				TagIt.log_message(
					"[TagIt] Tag \"" + clean_tag + "\" already in DB. Skipping.",
					TagIt.LogLevel.INFO)
				continue
		else:
			TagIt.create_tag(
				clean_tag,
				cat_id,
				tag["wiki"],
				group_id,
				tag["tooltip"].strip_edges(),
				tag["priority"])
	
		var tag_id: int = TagIt.get_tag_id(clean_tag)
		var group_suggestions: Array[int] = []
	
		for group_text in tag["group_suggestions"]:
			for group_name in all_groups:
				if Strings.nocasecmp_equal(group_text, group_name):
					group_suggestions.append(all_groups[group_name])
					break
		
		if not tag["parents"].is_empty():
			TagIt.add_parents(tag_id, Array(tag["parents"], TYPE_STRING, &"", null))
		
		if not tag["suggestions"].is_empty():
			TagIt.add_suggestions(
					tag_id,
					Array(
								tag["suggestions"],
								TYPE_STRING,
								&"",
								null))
		if not group_suggestions.is_empty():
			TagIt.add_group_suggestions(tag_id, group_suggestions)
		 
		if not tag["aliases"].is_empty():
			TagIt.add_aliases(
					Array(tag["aliases"],
							TYPE_STRING,
							&"",
							null),
					clean_tag)
	
	notify_import(true)


func db_tag_to_json(tag_id: int, path: String) -> void:
	var data := TagIt.get_tag_data(tag_id)
	var groups := TagIt.get_tag_groups()
	var cat_data := TagIt.get_category_data(data["category"])
	var group_suggestions: PackedStringArray = []
	var json_file := FileAccess.open(path, FileAccess.WRITE)
	
	for grp_sugg in data["suggested_groups"]:
		group_suggestions.append(groups[grp_sugg]["name"])
	
	var int_array: Array[int] = []
	int_array.assign(TagIt.get_icon_texture(TagIt.get_category_icon_id(data["category"])).get_image().save_webp_to_buffer())
	
	var tag = {
		"type": 0,
		"name": data["tag"],
		"priority": data["priority"],
		"is_valid": data["is_valid"],
		"category": {
			"name": cat_data["name"],
			"category_icon": int_array,
			"icon_name": TagIt.get_icon_name(cat_data["icon_id"]),
			"category_color": cat_data["icon_color"],
			"description": cat_data["description"]},
		"wiki": data["description"],
		"tooltip": data["tooltip"],
		"group": groups[data["group"]]["name"] if 0 < data["group"] else "",
		"group_desc": groups[data["group"]]["description"] if 0 < data["group"] else "",
		"parents": TagIt.get_tags_name(data["parents"]).values(),
		"suggestions": TagIt.get_tags_name(data["suggestions"]).values(),
		"aliases": TagIt.get_tags_name(data["aliases"]).values(),
		"group_suggestions": group_suggestions}
	
	json_file.store_string(JSON.stringify(tag, "\t"))
	json_file.close()


func db_group_to_json(tag_ids: Array[int], path: String) -> void:
	var icons: Array[Dictionary] = []
	var categories: Array[Dictionary] = []
	var tags: Array[Dictionary] = [] 
	var groups: Array[Dictionary] = []
	
	var all_groups: Dictionary = TagIt.get_tag_groups()
	var all_categories: Dictionary = TagIt.get_categories()
	
	for tag in tag_ids:
		var data: Dictionary = TagIt.get_tag_data(tag)

		var category: int = data["category"]
		var icon: String = TagIt.get_icon_name(TagIt.get_category_icon_id(category)).to_lower()
		var group_name: String = all_groups[data["group"]]["name"] if 0 < data["group"] else ""
		var cat_name: String = all_categories[category]["name"]
		var group_suggestions: PackedStringArray = []
		
		var _icon_idx: int = -1
		var _group_idx: int = -1
		var _cat_idx: int = -1
		
		for grp_sugg in data["suggested_groups"]:
			group_suggestions.append(all_groups[grp_sugg]["name"])
		
		var has_icon: bool = false
		
		for icon_dict in icons:
			_icon_idx += 1
			if Strings.nocasecmp_equal(icon_dict["name"], icon):
				has_icon = true
				break
		
		if not has_icon:
			_icon_idx = icons.size()
			var bits: Array[int] = []
			bits.assign(TagIt.get_icon_texture(all_categories[category]["icon_id"]).get_image().save_webp_to_buffer())
			icons.append({"name": icon, "bits": bits})
		
		var has_category: bool = false
		
		for cat_dict in categories:
			_cat_idx += 1
			if Strings.nocasecmp_equal(cat_dict["name"], cat_name):
				has_category = true
				break
		
		if not has_category:
			_cat_idx = categories.size()
			categories.append({
				"name": cat_name,
				"color": all_categories[category]["icon_color"],
				"icon": _icon_idx,
				"description": all_categories[category]["description"]})
		
		var has_group: bool = false
		
		if not group_name.is_empty():
			for group_dict in groups:
				_group_idx += 1
				if Strings.nocasecmp_equal(group_dict["name"], group_name):
					has_group = true
					break
			
			if not has_group:
				_group_idx = groups.size()
				groups.append({
					"name": group_name,
					"description": all_groups[data["group"]]["description"]})
		
		tags.append({
			"name": data["tag"],
			"priority": data["priority"],
			"is_valid": data["is_valid"],
			"category": _cat_idx,
			"wiki": data["description"],
			"tooltip": data["tooltip"],
			"group": _group_idx,
			"aliases": TagIt.get_tags_name(data["aliases"]).values(),
			"parents": TagIt.get_tags_name(data["parents"]).values(),
			"suggestions": TagIt.get_tags_name(data["suggestions"]).values(),
			"group_suggestions": group_suggestions})
	
	var json_data: Dictionary = {
		"type": 1,
		"icons": icons,
		"categories": categories,
		"groups": groups,
		"tags": tags}
	
	var json_file := FileAccess.open(path,FileAccess.WRITE)
	var json_text: String = JSON.stringify(json_data, "\t")
	
	json_file.store_string(json_text)
	json_file.close()


func heal_json_dict(dict: Dictionary) -> void:
	var band_aid: Dictionary = {
		"name": "",
		"priority": 0,
		"is_valid": true,
		"category": {
			"name": "generic",
			"description": "",
			"category_icon": TagIt.get_icon_texture(1).get_image().save_webp_to_buffer(),
			"icon_name": "Generic",
			"category_color": "ffffff"},
		"wiki": "",
		"tooltip": "",
		"group": "",
		"group_desc": "",
		"parents": Array([], TYPE_STRING, &"", null),
		"suggestions": Array([], TYPE_STRING, &"", null),
		"aliases": Array([], TYPE_STRING, &"", null),
		"group_suggestions": Array([], TYPE_STRING, &"", null)}
	
	dict.merge(band_aid)
	dict["category"].merge(band_aid["category"])
	dict["name"] = dict["name"].strip_edges().to_lower()
	if typeof(dict["priority"]) != TYPE_INT and typeof(dict["priority"]) != TYPE_FLOAT:
		dict["priority"] = 0
	if typeof(dict["is_valid"]) != TYPE_BOOL:
		dict["is_valid"] = true
	if typeof(dict["category"]["name"]) != TYPE_STRING or typeof(dict["category"]["description"]) != TYPE_STRING or typeof(dict["category"]["category_icon"]) != TYPE_ARRAY or typeof(dict["category"]["icon_name"]) != TYPE_STRING or typeof(dict["category"]["category_color"]) != TYPE_STRING:
		dict["category"] = band_aid["category"]
	
	for byte_idx in range(dict["category"]["category_icon"].size()):
		var type = typeof(dict["category"]["category_icon"][byte_idx])
		if type == TYPE_INT:
			continue
		elif type == TYPE_FLOAT:
			dict["category"]["category_icon"][byte_idx] = int(dict["category"]["category_icon"][byte_idx])
		elif type != TYPE_INT and type != TYPE_FLOAT:
			dict["category"] = band_aid["category"]
			break
		
		if 255 < typeof(dict["category"]["category_icon"][byte_idx]) or typeof(dict["category"]["category_icon"][byte_idx]) < 0:
			dict["category"] = band_aid["category"]
			break

	if typeof(dict["wiki"]) != TYPE_STRING:
		dict["wiki"] = ""
	if typeof(dict["tooltip"]) != TYPE_STRING:
		dict["tooltip"] = ""
	if typeof(dict["group"]) != TYPE_STRING:
		dict["group"] = ""
	if typeof(dict["group_desc"]) != TYPE_STRING:
		dict["group_desc"] = ""
	if typeof(dict["parents"]) != TYPE_ARRAY:
		dict["parents"] = Array([], TYPE_STRING, &"", null)
	else:
		var typed_array: Array[String] = []
		for parent in dict["parents"]:
			if typeof(parent) == TYPE_STRING:
				typed_array.append(parent)
		
		dict["parents"] = typed_array
	
	if typeof(dict["suggestions"]) != TYPE_ARRAY:
		dict["suggestions"] = Array([], TYPE_STRING, &"", null)
	else:
		var typed_array: Array[String] = []
		for suggestion in dict["suggestions"]:
			if typeof(suggestion) == TYPE_STRING:
				typed_array.append(suggestion)
		
		dict["suggestions"] = typed_array
	
	if typeof(dict["aliases"]) != TYPE_ARRAY:
		dict["aliases"] = Array([], TYPE_STRING, &"", null)
	else:
		var typed_array: Array[String] = []
		for alias in dict["aliases"]:
			if typeof(alias) == TYPE_STRING:
				typed_array.append(alias)
		dict["aliases"] = typed_array
		
	if typeof(dict["group_suggestions"]) != TYPE_ARRAY:
		dict["group_suggestions"] = Array([], TYPE_STRING, &"", null)
	else:
		var typed_array: Array[String] = []
		for group in dict["group_suggestions"]:
			if typeof(group) == TYPE_STRING:
				typed_array.append(group)
		dict["group_suggestions"] = typed_array


func _on_icon_created_or_deleted(_id: int) -> void:
	generate_icon_range()


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _save_required:
			if _saving:
				return
			backup_timer.paused = true
			var save_confirmation := preload("res://scenes/dialogs/unsaved_confirmation_dialog.gd").new()
			add_child.call_deferred(save_confirmation)
			await save_confirmation.ready
			save_confirmation.show()
			var result: int = await save_confirmation.dialog_finished
			
			if result == 0: # Save selected. Show Saving and wait for dialog
				var texture: Texture2D = tagger_container.get_project_thumbnail_image()
				
				if loaded_project._uuid.is_empty():
					_saving = true
					var process_in: bool = selector.is_processing_input() if selector != null else false
					if process_in:
						selector.set_process_input(false)
					
					var saver: ProjectSaveOverlay = PROJECT_SAVE.instantiate()
					add_child(saver)
					await saver.open(
							current_title,
							current_description,
							texture)
					var saver_result: Array = await saver.project_finished
					await saver.close(saver_result[0], false)
					saver.queue_free()
					if not saver_result[0]: # Save was cancelled
						if selector != null:
							selector.set_process_input(process_in)
						_saving = false
						backup_timer.paused = false
						return
					
					loaded_project._uuid = UUID.generate_new()
					loaded_project.title = saver_result[1]
					loaded_project.description = saver_result[2]
				save_current_project()
			
			elif result == 2: # Cancel
				save_confirmation.queue_free()
				backup_timer.paused = false
				return
		
		_close_signaled = true
		if not backup_timer.is_stopped():
			backup_timer.stop()
		# Signal the subthread to stop work
		hydrus_images.signal_close.emit() 
		
		if hydrus_images.is_connecting():
			hydrus_images.cancel_connection()
		
		if loading_image:
			hydrus_large_image.cancel_request()
		
		if 0 < hydrus_images.working:
			get_tree().create_timer(5.0).timeout.connect(func(): _cleanup_timeout = true)
			
			while 0 < hydrus_images.working and not _cleanup_timeout:
				await get_tree().process_frame # Wait before checking again
		
		if 0 < hydrus_images.working:
			TagIt.log_silent(
					"Program closed while subthread was still working",
					DataManager.LogLevel.INFO)
		
		tagger_container.clean_undo()
		hydrus_images.queue_free.call_deferred()
		project_backup.safe_exit()
		TagIt.quit_request()
