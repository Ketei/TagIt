extends PanelContainer


const EXPAND_DOWN_ICON = preload("res://icons/expand_down_icon.svg")
const EXPAND_UP_ICON = preload("res://icons/expand_up_icon.svg")

const SITE_CONFIRMATION_DIALOG = preload("res://scenes/dialogs/site_confirmation_dialog.tscn")
const SET_DESC_CATEGORY_DIALOG = preload("res://scenes/dialogs/set_desc_category_dialog.tscn")
const COLOR_PICKER_DIALOG = preload("res://scenes/dialogs/color_picker_dialog.tscn")
const ICON_SELECTION_DIALOG = preload("res://scenes/dialogs/icon_selection_dialog.tscn")
const CREATE_GROUP_DIALOG = preload("res://scenes/dialogs/create_group_dialog.tscn")
const SET_DESC_DIALOG = preload("res://scenes/dialogs/set_desc_dialog.tscn")

const COLOR_CONNECTED: Color = Color(0.441, 0.883, 0)
const COLOR_CONNECTING: Color = Color(0.88, 0.727, 0.104)
const COLOR_DISCONNECTED: Color = Color(0.78, 0.139, 0.117)


enum ConnectionStatus {
	DISCONNECTED = 0,
	CONNECTING = 1,
	CONNECTED = 2}

var TagIt: DataManager

var range_to_id: Dictionary[int, int] = {}
var hydrus_connection: ConnectionStatus = ConnectionStatus.DISCONNECTED:
	set(c):
		hydrus_connection = c
		var connected: bool = c == ConnectionStatus.CONNECTED
		var editable: bool = c != ConnectionStatus.CONNECTING
		
		load_img_chk_btn.disabled = not editable
		image_load_spn_bx.editable = editable
		
		key_ln_edt.editable = editable and not connected
		port_spn_bx.editable = editable and not connected
		connect_api_btn.disabled = not editable
		request_api_btn.disabled = c != ConnectionStatus.DISCONNECTED
		
		connection_status_txt_rect.texture = preload("res://icons/connected_icon.svg") if connected else preload("res://icons/disconnected_icon.svg")
		
		match c:
			ConnectionStatus.DISCONNECTED:
				connect_api_btn.text = "Connect"
				connection_status_txt_rect.modulate = COLOR_DISCONNECTED
			ConnectionStatus.CONNECTING:
				connect_api_btn.text = "Connecting..."
				connection_status_txt_rect.modulate = COLOR_CONNECTING
			ConnectionStatus.CONNECTED:
				connect_api_btn.text = "Disconnect"
				connection_status_txt_rect.modulate = COLOR_CONNECTED

@onready var splash_opt_btn: OptionButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/SplashScreen/MainContainer/HBoxContainer/SplashOptBtn
@onready var load_img_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/EnableContainer/ToggleContainer/LoadImgChkBtn

@onready var image_load_spn_bx: SpinBox = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/EnableContainer/ToggleContainer/ImageLoadSpnBx
@onready var port_spn_bx: SpinBox = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/ApiContainer/PortContainer/PortSpnBx
@onready var key_ln_edt: LineEdit = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/ApiContainer/KeyContainer/KeyLnEdt
@onready var request_api_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/ApiContainer/ButtonsContainer/RequestAPIBtn
@onready var connect_api_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/ApiContainer/ButtonsContainer/ConnectAPIBtn

@onready var request_sugg_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ESixApiPanel/MainContainer/SuggestionsContainer/RequestSuggChkBtn
@onready var relevancy_spn_bx: SpinBox = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ESixApiPanel/MainContainer/RelevancyContainer/MainContainer/RelevancySpnBx
@onready var api_container: HBoxContainer = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/ApiContainer
@onready var expand_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/EnableContainer/InfoContainer/ExpandBtn

@onready var connection_status_txt_rect: TextureRect = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ImagesPanel/MainContainer/ApiContainer/ButtonsContainer/ConnectionStatusTxtRect
@onready var hydrus_node: HydrusWorker = $"../../HydrusNode"

@onready var category_tree: Tree = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/MainContainer/CategoryContainer/CategoryTree
@onready var icons_tree: Tree = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/MainContainer/IconsContainer/IconsTree
@onready var groups_tree: Tree = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/MainContainer/GroupsContainer/GroupsTree
@onready var sites_tree: Tree = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/SitesAliasContainer/DataContainer/SitesTree

@onready var results_per_srch_spn_bx: SpinBox = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ResultsPerSearchPanel/MainContainer/HBoxContainer/ResPerSrchSpnBx

@onready var search_esix_tags_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/ESixApiPanel/MainContainer/SearchContainer/SearchESixTagsBtn
@onready var autofill_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/AutofillPanel/MainContainer/AutofillChkBtn
@onready var include_invalid_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/InvalidPanel/MainContainer/IncludeInvalidChkBtn
@onready var blacklist_remove_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/BlacklistPanel/MainContainer/BlacklistRemoveChkBtn
@onready var link_e_six_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/LinksPanel/MainContainer/LinkESixChkBtn
@onready var blacklist_used_chk_btn: CheckButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/BlacklistUsedPanel/MainContainer/BlacklistUsedChkBtn
@onready var backup_freq_spn_bx: SpinBox = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/AutosavePanel/MainContainer/HBoxContainer/BackupFreqSpnBx
@onready var new_site_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/SitesAliasContainer/DataContainer/ButtonsContainer/NewSiteBtn

@onready var hydrus_requester: HTTPRequest = $"../../HydrusRequester"
@onready var new_cat_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/MainContainer/CategoryContainer/TitleContainer/NewCatBtn
@onready var new_group_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/MainContainer/GroupsContainer/TitleContainer/NewGroupBtn
@onready var new_icon_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/CustomDataPanel/AllContainer/MainContainer/IconsContainer/TitleContainer/NewIconBtn
@onready var default_site_opt_btn: OptionButton = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/SitePanel/MainContainer/OptionsContainer/DefaultSiteOptBtn
@onready var logs_txt_edt: TextEdit = $SettingsMargin/MainContainer/LogsContainer/PanelContainer/MarginContainer/SettingsLogsTxtEdt
@onready var clear_logs_btn: Button = $SettingsMargin/MainContainer/LogsContainer/LogsHeader/ClearLogsBtn

@onready var export_bod_json_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/WizardBodies/MainContainer/HBoxContainer/ExportBodJsonBtn
@onready var export_cloth_json_btn: Button = $SettingsMargin/MainContainer/AllScrlContainer/SettingsContainer/WizardClothing/MainContainer/HBoxContainer/ExportClothJsonBtn


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	TagIt = SingletonManager.TagIt
	
	_setup_trees()
	
	if WizardBodyData.body_json_exists():
		export_bod_json_btn.text = "Open File"
	else:
		export_bod_json_btn.text = "Export"
	
	if WizardBodyData.clothing_json_exists():
		export_cloth_json_btn.text = "Open File"
	else:
		export_cloth_json_btn.text = "Export"
	
	api_container.visible = false
	
	var has_splash: bool = DataManager.using_custom_splash()
	splash_opt_btn.select(int(has_splash))
	
	port_spn_bx.value = TagIt.settings.hydrus_port
	key_ln_edt.text = TagIt.settings.hydrus_key
	
	results_per_srch_spn_bx.value = TagIt.settings.results_per_search
	autofill_chk_btn.button_pressed = TagIt.settings.use_autofill
	include_invalid_chk_btn.button_pressed = TagIt.settings.include_invalid
	blacklist_remove_chk_btn.button_pressed = TagIt.settings.blacklist_removed
	link_e_six_chk_btn.button_pressed = TagIt.settings.link_to_esix
	load_img_chk_btn.button_pressed = TagIt.settings.load_wiki_images
	search_esix_tags_btn.button_pressed = TagIt.settings.search_tags_on_esix
	if load_img_chk_btn.button_pressed:
		image_load_spn_bx.editable = true
		key_ln_edt.editable = true
		port_spn_bx.editable = true
		request_api_btn.disabled = false
		connect_api_btn.disabled = false
	image_load_spn_bx.value = TagIt.settings.wiki_images
	request_sugg_chk_btn.button_pressed = TagIt.settings.request_suggestions
	relevancy_spn_bx.value = TagIt.settings.suggestion_relevancy
	relevancy_spn_bx.editable = request_sugg_chk_btn.button_pressed
	blacklist_used_chk_btn.button_pressed = TagIt.settings.blacklist_used_suggestions
	backup_freq_spn_bx.value = SingletonManager.TagIt.settings.backup_frequency
	
	expand_btn.pressed.connect(_on_expand_api_pressed)
	new_site_btn.pressed.connect(_on_new_site_pressed)
	splash_opt_btn.item_selected.connect(_on_splash_idx_selected)
	load_img_chk_btn.toggled.connect(_on_toggle_images_changed)
	
	category_tree.set_category_desc_pressed.connect(_on_set_category_desc)
	category_tree.set_category_color_pressed.connect(_on_set_category_color)
	category_tree.category_icon_changed.connect(_on_category_icon_changed)
	category_tree.category_deleted.connect(_on_category_deleted)
	
	new_cat_btn.pressed.connect(_on_create_category_pressed)
	
	groups_tree.group_desc_updated.connect(_on_set_group_desc)
	groups_tree.group_deleted.connect(_on_group_deleted)
	new_group_btn.pressed.connect(_on_create_group_pressed)
	icons_tree.icon_deleted.connect(_on_delete_icon)
	
	new_icon_btn.pressed.connect(_on_create_icon_pressed)
	connect_api_btn.pressed.connect(_on_connect_to_hydrus_pressed)
	request_api_btn.pressed.connect(_on_request_pressed)
	request_sugg_chk_btn.toggled.connect(_on_request_tags_toggled)
	autofill_chk_btn.toggled.connect(_on_autofill_toggled)
	include_invalid_chk_btn.toggled.connect(_on_include_invalid_toggled)
	blacklist_remove_chk_btn.toggled.connect(_on_blacklist_suggestions_toggled)
	link_e_six_chk_btn.toggled.connect(_on_link_esix_toggled)
	request_sugg_chk_btn.toggled.connect(_on_request_suggestions_toggled)
	relevancy_spn_bx.value_changed.connect(_on_suggest_relevancy_value_changed)
	default_site_opt_btn.item_selected.connect(_on_default_site_changed)
	search_esix_tags_btn.toggled.connect(_on_search_esix_tags_toggled)
	results_per_srch_spn_bx.value_changed.connect(_on_results_per_search_changed)
	image_load_spn_bx.value_changed.connect(_on_wiki_image_amount_changed)
	clear_logs_btn.pressed.connect(_on_clear_logs_pressed)
	blacklist_used_chk_btn.toggled.connect(_on_blacklist_used_suggestions_toggled)
	backup_freq_spn_bx.value_changed.connect(_on_backup_timer_changed)
	sites_tree.website_activated.connect(_on_website_activated)
	
	export_bod_json_btn.pressed.connect(_on_export_bodies_json_pressed)
	export_cloth_json_btn.pressed.connect(_on_export_clothing_json_pressed)
	
	TagIt.icon_deleted.connect(_on_icon_deleted)
	TagIt.hydrus_connection_changed.connect(_on_hydrys_connection_changed)
	TagIt.message_logged.connect(log_message)


func request_hydrus_permissions(port: int) -> String:
	var ip_address: String = HydrusWorker.LOCAL_ADDRESS % port
	var url: String = ip_address.path_join("request_new_permissions?name=TagIt%20-%20Tag%20List%20Assistant&basic_permissions=%5B3%5D")
	#var request_url: String = LOCAL_ADDRESS.format([str(port)]) + "request_new_permissions?name=TagIt%20-%20Tag%20List%20Assistant&basic_permissions=%5B3%5D"
	
	SingletonManager.TagIt.log_message(
		"Requesting Hydrus access key.",
		SingletonManager.TagIt.LogLevel.INFO)
	
	var request_error := hydrus_requester.request(url)
	
	if request_error != OK:
		SingletonManager.TagIt.log_message(
			"HTTP response (Hydrus): " + "\nCouldn't create request. Error: " + str(request_error),
			SingletonManager.TagIt.LogLevel.INFO)
		return ""
	
	var client_response: Array = await hydrus_requester.request_completed
	
	SingletonManager.TagIt.log_message(
		"HTTP response (Hydrus): " + str(client_response[0]) + "\nHydrus response: " + str(client_response[1]),
		SingletonManager.TagIt.LogLevel.INFO)
	
	if client_response[0] != OK or client_response[1] != 200:
		return ""
	
	var json: JSON = JSON.new()
	
	json.parse(client_response[3].get_string_from_utf8())
	
	return json.data["access_key"]


func log_message(msg: String) -> void:
	if 201 < logs_txt_edt.get_line_count():
		var first_line: String = logs_txt_edt.get_line(0)
		logs_txt_edt.text = logs_txt_edt.text.substr(
				first_line.length()).strip_edges(true, false)
	
	if 1000 < msg.length():
		logs_txt_edt.text += msg.substr(0, 1000) + "\n"
	else:
		logs_txt_edt.text += msg + "\n"


func _on_export_bodies_json_pressed() -> void:
	if not WizardBodyData.body_json_exists():
		WizardBodyData.export_body_entries()
	
	export_bod_json_btn.text = "Open File"
	
	if not WizardBodyData.open_body_entries():
		SingletonManager.TagIt.log_message(
				"Couldn't open JSON.",
				DataManager.LogLevel.ERROR)


func _on_export_clothing_json_pressed() -> void:
	if not WizardBodyData.clothing_json_exists():
		WizardBodyData.export_clothing_entries()
	
	export_cloth_json_btn.text = "Open File"
	
	if not WizardBodyData.open_clothing_entries():
		SingletonManager.TagIt.log_message(
				"Couldn't open JSON.",
				DataManager.LogLevel.ERROR)


func _setup_trees() -> void:
	range_to_id.clear()
	
	var icon_textures: Dictionary[int, Texture2D] = {}
	var icon_names: Dictionary[int, String] = {}
	
	var idx: int = 0
	for icon in TagIt.icons:
		var icon_name: String = TagIt.get_icon_name(icon)
		var icon_texture: Texture2D = TagIt.get_icon_texture(icon)
		icon_textures[icon] = icon_texture
		icon_names[icon] = icon_name
		range_to_id[idx] = icon
		idx += 1
	
	var icon_ids: Array[int] = []
	icon_ids.assign(icon_textures.keys())
	
	var names_array: Array[String] = []
	
	for icon_id in icon_ids:
		var i_name: String = icon_names.get(icon_id, "")
		var i_tex: Texture2D = icon_textures.get(icon_id)
		names_array.append(i_name)
		icons_tree.add_icon(icon_id, i_name, i_tex)
	
	var icon_string: String = ",".join(names_array)
	
	category_tree.icon_range = icon_ids.size() - 1
	category_tree.icon_string = icon_string
	
	var categories: Dictionary = TagIt.get_categories()
	var sites: Dictionary = TagIt.get_sites()
	var groups: Dictionary = TagIt.get_tag_groups()
	
	for category in categories:
		var data: Dictionary = categories[category]
		var icon_id: int = data["icon_id"]
		category_tree.create_category(
				data["name"],
				data["description"],
				category,
				icon_ids.find(icon_id),
				icon_textures.get(icon_id),
				Color.from_string(data["icon_color"], Color.WHITE))
	
	for site in sites:
		sites_tree.add_site(
				sites[site]["name"], site)
	
	for group in groups:
		groups_tree.create_group(
				groups[group]["name"],
				group)


func _on_splash_idx_selected(idx: int) -> void:
	var id: int = splash_opt_btn.get_item_id(idx)
	
	match id:
		0:
			var cfg: ConfigFile = DataManager.get_app_config()
			var fallback: String = ProjectSettings.globalize_path("user://custom_splash.webp")
			var file_path: String = cfg.get_value("Splash", "file", fallback)
			if FileAccess.file_exists(file_path):
				OS.move_to_trash(file_path)
			DataManager.set_splash_file("")
		1:
			splash_opt_btn.disabled = true
			var valid_images: Dictionary = {
				"Valid Images": ["png", "jpg", "jpeg", "webp", "gif"],
				"Images": ["png", "jpg", "jpeg", "webp"],
				"Animated Images": ["gif"]}
			var new_file_dialog := TagItFileDialog.new()
			for type in valid_images:
				for format in valid_images[type]:
					new_file_dialog.add_filter_extension(type, format)
			new_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
			new_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
			new_file_dialog.use_native_dialog = true
			add_child(new_file_dialog)
			new_file_dialog.show()
			
			var result: Array = await new_file_dialog.dialog_finished
			new_file_dialog.queue_free()
			splash_opt_btn.disabled = false
			if not result[0]:
				splash_opt_btn.select(0)
				return
			
			var path: String = result[1]
			var ext: String = path.get_extension()
			
			if ext == "gif":
				var new_path: String = ProjectSettings.globalize_path("user://custom_splash.gif")
				var err: int = DirAccess.copy_absolute(
						path,
						new_path)
				if err == OK:
					DataManager.set_splash_file("custom_splash.gif")
				else:
					splash_opt_btn.select(0)
					TagIt.log_message(
							"Couldn't save custom splash. Error: %s" % error_string(err),
							DataManager.LogLevel.ERROR)
			else:
				var img: Image = Image.load_from_file(path)
				if img == null:
					splash_opt_btn.select(0)
					TagIt.log_message(
							"Couldn't save custom splash. Image couldn't be loaded",
							DataManager.LogLevel.ERROR)
					return
				var resized_img: Image = DataManager.resize_image_to_constraints(img)
				var err: int = resized_img.save_webp(
						ProjectSettings.globalize_path("user://custom_splash.webp"),
						false,
						1.0)
				
				if err == OK:
					DataManager.set_splash_file("custom_splash.webp")
				else:
					splash_opt_btn.select(0)
					TagIt.log_message(
							"Couldn't save custom splash. Error: %s" % error_string(err),
							DataManager.LogLevel.ERROR)


func _on_toggle_images_changed(is_enabled: bool) -> void:
	SingletonManager.TagIt.settings.load_wiki_images = is_enabled
	port_spn_bx.editable = is_enabled
	key_ln_edt.editable = is_enabled
	image_load_spn_bx.editable = is_enabled
	request_api_btn.disabled = not is_enabled
	connect_api_btn.disabled = not is_enabled


func _on_request_tags_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.request_suggestions = is_toggled
	relevancy_spn_bx.editable = is_toggled


func _on_expand_api_pressed() -> void:
	api_container.visible = not api_container.visible
	expand_btn.icon = EXPAND_UP_ICON if api_container.visible else EXPAND_DOWN_ICON


func _on_hydrys_connection_changed(connected: bool) -> void:
	if connected:
		hydrus_connection = ConnectionStatus.CONNECTED
	else:
		hydrus_connection = ConnectionStatus.DISCONNECTED


func set_connection_gui_enabled(enable: bool) -> void:
	load_img_chk_btn.disabled = not enable
	image_load_spn_bx.editable = enable
	request_api_btn.disabled = not enable
	connect_api_btn.disabled = not enable
	key_ln_edt.editable = enable
	port_spn_bx.editable = enable


func _on_connect_to_hydrus_pressed() -> void:
	var connected: bool = false
	
	if not TagIt.is_connected_to_hydrus():
		hydrus_connection = ConnectionStatus.CONNECTING
		connected = await hydrus_node.connect_to_hydrus(int(port_spn_bx.value), key_ln_edt.text.strip_edges())
	
	hydrus_connection = ConnectionStatus.CONNECTED if connected else ConnectionStatus.DISCONNECTED
	TagIt._hydrus_connected = connected


func _on_website_activated(site: int) -> void:
	var website_data: Dictionary = SingletonManager.TagIt.get_site_data(site)
	
	var whitespace_readable: String = website_data["whitespace"]
	var separator_readable: String = website_data["separator"]
	
	whitespace_readable = whitespace_readable.replace("\t", "\\t").replace("\n", "\\n")
	separator_readable = separator_readable.replace("\t", "\\t").replace("\n", "\\n")
	
	var new_site_dialog := SITE_CONFIRMATION_DIALOG.instantiate()
	new_site_dialog.is_create = false
	add_child(new_site_dialog)
	new_site_dialog.site_name_ln_edt.text = website_data["name"]
	new_site_dialog.whitespace_ln_edt.text = whitespace_readable
	new_site_dialog.separator_ln_edit.text = separator_readable
	new_site_dialog.use_prefix_btn.button_pressed = website_data["use_prefix"]
	new_site_dialog.show()
	new_site_dialog.focus_first()
	var response = await new_site_dialog.site_concluded
	new_site_dialog.queue_free()
	if not response[0]:
		return
	var n: String = response[1]
	var w: String = response[2]
	var s: String = response[3]
	var p: bool = response[4]
	
	var d_n: bool = n != website_data["name"]
	var d_w: bool = w != website_data["whitespace"]
	var d_s: bool = s != website_data["separator"]
	var d_p: bool = p != website_data["use_prefix"]
	
	var rows_to_update: Dictionary = {}
	
	if d_n:
		rows_to_update["name"] = n
	if d_w:
		rows_to_update["whitespace"] = w
	if d_s:
		rows_to_update["separator"] = s
	if d_p:
		rows_to_update["use_prefix"] = p
	
	if not rows_to_update.is_empty():
		SingletonManager.TagIt.update_site(site, rows_to_update)


func _on_new_site_pressed() -> void:
	var new_site_dialog := SITE_CONFIRMATION_DIALOG.instantiate()
	add_child(new_site_dialog)
	new_site_dialog.show()
	new_site_dialog.focus_first()
	var response = await new_site_dialog.site_concluded
	if response[0]:
		var site_id: int = SingletonManager.TagIt.create_site(response[1], response[2], response[3], response[4])
		sites_tree.add_site(response[1], site_id)
	new_site_dialog.queue_free()


func _on_set_category_desc(id: int) -> void:
	var new_desc_window = SET_DESC_CATEGORY_DIALOG.instantiate()
	add_child(new_desc_window)
	new_desc_window.set_desc(SingletonManager.TagIt.get_category_column(id, "description"))
	new_desc_window.set_prefix(SingletonManager.TagIt.get_hydrus_category_prefix(id))
	new_desc_window.show()
	new_desc_window.focus_first()
	
	var response: Array = await new_desc_window.dialog_finished
	if response[0]:
		SingletonManager.TagIt.update_category(id, {"description": response[1]})
		if response[2].is_empty():
			SingletonManager.TagIt.remove_hydrus_category_prefix(id)
		else:
			SingletonManager.TagIt.set_hydrus_category_prefix(
				id,
				response[2])
	
	new_desc_window.queue_free()


func _on_set_category_color(id: int, initial: String) -> void:
	var color_dialog := COLOR_PICKER_DIALOG.instantiate()
	add_child(color_dialog)
	color_dialog.set_color(initial)
	color_dialog.show()
	color_dialog.focus_first()
	
	var response: Array = await color_dialog.dialog_finished
	
	if response[0]:
		TagIt.set_category_icon_color(id, response[1])
	
	color_dialog.queue_free()


func _on_category_icon_changed(cat_id: int, range_selected: int) -> void:
	if range_to_id.has(range_selected):
		var id: int = range_to_id[range_selected]
		SingletonManager.TagIt.set_category_icon(
				cat_id,
				id)


func _on_category_deleted(id: int) -> void:
	SingletonManager.TagIt.delete_category(id)


func _on_request_pressed() -> void:
	request_api_btn.disabled = true
	connect_api_btn.disabled = true
	
	var access_key: String = await request_hydrus_permissions(int(port_spn_bx.value))
	
	if not access_key.is_empty():
		key_ln_edt.text = access_key
	
	request_api_btn.disabled = false
	connect_api_btn.disabled = false


func _on_create_icon_pressed() -> void:
	var new_icon_select := ICON_SELECTION_DIALOG.instantiate()
	add_child(new_icon_select)
	new_icon_select.show()
	new_icon_select.focus_first()
	var response: Array = await new_icon_select.icon_finished
	new_icon_select.queue_free()
	if not response[0]:
		return
	
	var icon_id: int = TagIt.save_icon(
			response[1],
			response[2])
	var range_int: int = range_to_id.size()
	range_to_id[range_int] = icon_id
	
	var range_id: Array = range_to_id.keys()
	range_id.sort()
	
	var items: Array[String] = []
	for r_id in range_id:
		items.append(TagIt.get_icon_name(range_to_id[r_id]))
	
	var new_string: String = ",".join(items)
	category_tree.icon_range = range_to_id.size() - 1
	category_tree.icon_string = new_string


func _on_create_category_pressed() -> void:
	var dialog_window := CREATE_GROUP_DIALOG.instantiate()
	dialog_window.title = "Create Category..."
	add_child(dialog_window)
	dialog_window.show()
	dialog_window.focus_first()
	
	var result = await dialog_window.dialog_finished
	
	if result[0]:
		SingletonManager.TagIt.create_category(result[1], result[2])
	
	dialog_window.queue_free()


func _on_set_group_desc(id: int) -> void:
	var new_desc_window = SET_DESC_DIALOG.instantiate()
	add_child(new_desc_window)
	new_desc_window.set_desc(
			SingletonManager.TagIt.get_tag_group_cell(id, "description"))
	new_desc_window.show()
	new_desc_window.focus_first()
	
	var response: Array = await new_desc_window.dialog_finished
	if response[0]:
		SingletonManager.TagIt.set_group_desc(id, response[1])
	new_desc_window.queue_free()


func _on_group_deleted(group_id: int) -> void:
	SingletonManager.TagIt.remove_tag_group(group_id)


func _on_create_group_pressed() -> void:
	var dialog_window = CREATE_GROUP_DIALOG.instantiate()
	add_child(dialog_window)
	dialog_window.show()
	dialog_window.focus_first()
	
	var result = await dialog_window.dialog_finished
	dialog_window.queue_free()
	
	if not result[0]:
		return
	var new_name: String = result[1]
	var id: int = SingletonManager.TagIt.create_tag_group(new_name, result[2])
	groups_tree.create_group(
		new_name,
		id)


func _on_delete_icon(id: int) -> void:
	SingletonManager.TagIt.delete_icon(id)


func _on_icon_deleted(icon_id: int) -> void:
	var new_range: Dictionary[int, int] = {}
	
	var old_ranges: Array = range_to_id.keys()
	old_ranges.sort()
	
	var idx: int = 0
	for range_id in old_ranges:
		var id: int = range_to_id[range_id]
		if id == icon_id:
			continue
		new_range[idx] = id
	
	range_to_id = new_range
	
	var range_id: Array = range_to_id.keys()
	range_id.sort()
	
	var items: Array[String] = []
	for r_id in range_id:
		items.append(TagIt.get_icon_name(range_to_id[r_id]))
	
	var new_string: String = ",".join(items)
	category_tree.icon_range = range_to_id.size() - 1
	category_tree.icon_string = new_string


func _on_autofill_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.use_autofill = is_toggled


func _on_include_invalid_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.include_invalid = is_toggled


func _on_default_site_changed(default_site: int) -> void:
	SingletonManager.TagIt.settings.default_site = default_site


func _on_suggest_relevancy_value_changed(new_value: int) -> void:
	SingletonManager.TagIt.settings.suggestion_relevancy = new_value


func _on_request_suggestions_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.request_suggestions = is_toggled


func _on_blacklist_suggestions_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.blacklist_removed = is_toggled


func _on_link_esix_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.link_to_esix = is_toggled


func _on_wiki_image_amount_changed(new_amount: int) -> void:
	SingletonManager.TagIt.settings.wiki_images = new_amount


func _on_results_per_search_changed(new_amount: int) -> void:
	SingletonManager.TagIt.settings.results_per_search = new_amount


func _on_search_esix_tags_toggled(is_toggled: bool) -> void:
	SingletonManager.TagIt.settings.search_tags_on_esix = is_toggled


func _on_clear_logs_pressed() -> void:
	logs_txt_edt.clear()


func _on_blacklist_used_suggestions_toggled(enabled: bool) -> void:
	SingletonManager.TagIt.settings.blacklist_used_suggestions = enabled


func _on_backup_timer_changed(new_time: float) -> void:
	SingletonManager.TagIt.settings.backup_frequency = clampi(
			int(new_time),
			0,
			60)
