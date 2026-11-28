extends PanelContainer


enum MediaStatus {
	STOPPED,
	PAUSED,
	PLAYING
}

enum MediaType {
	NONE,
	IMAGE,
	GIF,
}

const ESIX_SEARCH_URL: String = "https://e621.net/wiki_pages/show_or_new?title=%s"

const THUMBNAILS: String = "get_files/thumbnail?file_id=%d"
const SEARCH: String = "get_files/search_files?tags="
const HYDRUS_FILE_ENDPOINT: String = "get_files/file?file_id=%d"

var TagIt: DataManager

var image_type: MediaType = MediaType.NONE:
	set(i):
		image_type = i
		var vid: bool = i == MediaType.GIF
		playback_controls.visible = vid
		gif_player.visible = vid
		image_rect.visible = i == MediaType.IMAGE
		viewer_container.visible = image_type != MediaType.NONE

var playback_status: MediaStatus = MediaStatus.STOPPED:
	set(p):
		playback_status = p
		if p != MediaStatus.PLAYING:
			play_pause_btn.icon = preload("uid://bwrwxwuiprvbp")
		else:
			play_pause_btn.icon = preload("uid://bhjabr4vq7pc6")

var current_frame: int = 0
var frame_count: int = 0
var image_index: int = -1
var _spinner_tween: Tween
var _loading_image: bool = false
var _loading_thumbnails: bool = false:
	set(is_loading):
		_loading_thumbnails = is_loading
		reload_images_button.disabled = is_loading
		thumbnail_size_changer.disabled = is_loading

var _current_wiki_search: String = ""

@onready var images_side: VBoxContainer = $WikiMargin/WikiContainer/ImageContainer

@onready var image_rect: TextureRect = $ViewerContainer/VBoxContainer/ScrollZoomView/Control/TextureRect
@onready var gif_player: GifTextureRect = $ViewerContainer/VBoxContainer/ScrollZoomView/Control/GifTextureRect
@onready var throbber: TextureProgressBar = $ThrobberContainer/Throbber
@onready var image_viewer: ScrollZoomView = $ViewerContainer/VBoxContainer/ScrollZoomView
@onready var throbber_container: MarginContainer = $ThrobberContainer
@onready var viewer_container: PanelContainer = $ViewerContainer
@onready var wiki_search_ln_edt: LineEdit = $WikiMargin/WikiContainer/WikiInfoContainer/SearchContainer/WikiSearchLnEdt
@onready var wiki_scroll_ctnr: ScrollContainer = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/WikiScrollCtnr
@onready var parents_scroll_container: ScrollContainer = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/ParentsContainer/DataContainer/ScrollContainer
@onready var aliases_scroll_container: ScrollContainer = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/AliasesContainer/DataContainer/ScrollContainer
@onready var reload_images_button: Button = $WikiMargin/WikiContainer/ImageContainer/WikiDets/ReloadImagesButton
@onready var thumbnails_scroll_container: ScrollContainer = $WikiMargin/WikiContainer/ImageContainer/ScrollContainer
@onready var search_btn: Button = $WikiMargin/WikiContainer/WikiInfoContainer/SearchContainer/SearchBtn
@onready var images_container: HFlowContainer = $WikiMargin/WikiContainer/ImageContainer/ScrollContainer/ImagesContainer
@onready var thumbnail_size_changer: OptionButton = $WikiMargin/WikiContainer/ImageContainer/WikiDets/ThumbSize/ThumbnailSizeChanger

@onready var title_lbl: Label = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/WikiTitleCtnr/TitleLbl
@onready var cat_lbl: Label = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/WikiTitleCtnr/CatContainer/WikiCatLbl
@onready var prio_lbl: Label = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/WikiTitleCtnr/CatContainer/WikiPrioLbl
@onready var rtl: RichTextLabel = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/WikiScrollCtnr/WikiRTL
@onready var parents_container: VBoxContainer = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/ParentsContainer
@onready var aliases_container: VBoxContainer = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/AliasesContainer
@onready var parents_label: Label = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/ParentsContainer/DataContainer/ScrollContainer/ParentsLabel
@onready var aliases_label: Label = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/AliasesContainer/DataContainer/ScrollContainer/AliasesLabel
@onready var section_separator: HSeparator = $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/SectionSeparator

@onready var esix_search_btn: Button = $WikiMargin/WikiContainer/WikiInfoContainer/SearchContainer/eSixSearchBtn

@onready var playback_controls: HBoxContainer = $ViewerContainer/VBoxContainer/PlaybackControls
@onready var play_pause_btn: Button = $ViewerContainer/VBoxContainer/PlaybackControls/PlayPauseBtn
@onready var stop_btn: Button = $ViewerContainer/VBoxContainer/PlaybackControls/StopBtn

@onready var hydrus_images: HydrusWorker = $"../../HydrusNode"
@onready var hydrus_large_image: HTTPRequest = $"../../HydrusLargeImage"
@onready var hydrus_requester: HTTPRequest = $"../../HydrusRequester"


func _ready() -> void:
	TagIt = SingletonManager.TagIt
	
	if visible:
		visible = false
	var wiki_scroll: VScrollBar = wiki_scroll_ctnr.get_v_scroll_bar()
	var parent_scroll: HScrollBar = parents_scroll_container.get_h_scroll_bar()
	var alias_scroll: HScrollBar = aliases_scroll_container.get_h_scroll_bar()
	
	set_process_input(false)
	
	viewer_container.visible = false
	throbber_container.visible = false
	section_separator.visible = false
	parents_container.visible = false
	aliases_container.visible = false
	
	images_side.visible = SingletonManager.TagIt.settings.load_wiki_images
	
	wiki_scroll.custom_step = 23
	parent_scroll.custom_step = 23
	alias_scroll.custom_step = 23
	wiki_scroll.focus_neighbor_top = wiki_scroll.get_path()
	wiki_scroll.focus_neighbor_bottom = wiki_scroll.get_path()
	parent_scroll.focus_neighbor_left = parent_scroll.get_path()
	parent_scroll.focus_neighbor_right = parent_scroll.get_path()
	alias_scroll.focus_neighbor_left = alias_scroll.get_path()
	alias_scroll.focus_neighbor_right = alias_scroll.get_path()
	wiki_scroll.focus_previous = $"../MenuMargin/MenuContainer/TabBar".get_path()
	
	wiki_search_ln_edt.use_timer = TagIt.settings.use_autofill
	
	thumbnail_size_changer.select(
			posmod(
				SingletonManager.TagIt.settings.wiki_thumbnail_size,
				thumbnail_size_changer.item_count))
	
	match thumbnail_size_changer.selected:
		0:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(100, 100))
		1:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(150, 150))
		2:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(300, 300))
		3:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(600, 600))
	
	thumbnails_scroll_container.thumbnail_pressed.connect(_on_wiki_thumbnail_pressed)
	play_pause_btn.pressed.connect(_on_play_pressed)
	stop_btn.pressed.connect(_on_stop_pressed)
	visibility_changed.connect(_on_visibility_changed)
	wiki_search_ln_edt.timer_finished.connect(_on_wiki_timer_timeout)
	hydrus_images.full_image_loaded.connect(_on_wiki_image_loaded)
	reload_images_button.pressed.connect(_on_reload_images_pressed)
	wiki_search_ln_edt.text_submitted.connect(_on_wiki_searched)
	search_btn.pressed.connect(_on_wiki_search_button_pressed)
	esix_search_btn.pressed.connect(_on_esix_wiki_search)
	thumbnail_size_changer.item_selected.connect(_on_thumbnail_size_changed)
	hydrus_images.frames_created.connect(_on_wiki_frame_created)
	hydrus_images.frames_loading_finished.connect(_on_frames_loading_finished)
	
	TagIt.settings.autofill_toggled.connect(_on_autofill_toggled)
	TagIt.settings.use_wiki_images_toggled.connect(_on_load_images_toggled)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.echo or not event.pressed:
			return
		var _handled: bool = false
		
		if image_type != MediaType.NONE:
			if event.keycode == KEY_ESCAPE:
				if not throbber_container.visible:
					if image_type != MediaType.NONE:
						if image_type == MediaType.GIF:
							if playback_status != MediaStatus.STOPPED:
								gif_player.stop()
						image_type = MediaType.NONE
						image_index = -1
				_handled = true
			elif event.keycode == KEY_RIGHT:
				_on_wiki_next_image(image_index)
				_handled = true
			elif event.keycode == KEY_LEFT:
				_on_wiki_previous_image(image_index)
				_handled = true
		else:
			if event.keycode == KEY_F and event.ctrl_pressed and not event.shift_pressed:
				if not wiki_search_ln_edt.has_focus():
					wiki_search_ln_edt.grab_focus()
				wiki_search_ln_edt.select_all()
				wiki_search_ln_edt.caret_column = wiki_search_ln_edt.text.length()
				_handled = true
			else:
				if event.ctrl_pressed or event.alt_pressed:
					return
				
				var focused_node: Control = get_viewport().gui_get_focus_owner()
				if focused_node is LineEdit:
					if focused_node.is_editing():
						return
				elif focused_node is TextEdit:
					if focused_node.editable:
						return
				elif focused_node is Tree:
					if 0 < focused_node.get_root().get_child_count():
						return
				
				var printable: bool = 32 <= event.unicode and event.unicode != 127
				var deletion: bool = event.keycode == KEY_BACKSPACE or event.keycode == KEY_DELETE
				if printable or deletion:
					wiki_search_ln_edt.grab_focus()
					wiki_search_ln_edt.caret_column = wiki_search_ln_edt.text.length()
				
		if _handled:
			get_viewport().set_input_as_handled()


func search_available() -> bool:
	return wiki_search_ln_edt.editable


func search_for_tag(tag: String, overwrite_search: bool = true) -> void:
	if overwrite_search:
		wiki_search_ln_edt.text = tag
	_on_wiki_searched(tag)


func update_focus() -> void:
	await get_tree().process_frame
	var wiki_scroll: VScrollBar = wiki_scroll_ctnr.get_v_scroll_bar()
	var parent_scroll: HScrollBar = parents_scroll_container.get_h_scroll_bar()
	var alias_scroll: HScrollBar = aliases_scroll_container.get_h_scroll_bar()
	
	var parent_active: bool = parent_scroll.visible and $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/ParentsContainer.visible
	var alias_active: bool = alias_scroll.visible and $WikiMargin/WikiContainer/WikiInfoContainer/InfoMargin/InfoContainer/AliasesContainer.visible
	var wiki_active: bool = wiki_scroll.visible
	
	wiki_scroll.focus_mode = Control.FOCUS_ALL if wiki_active else Control.FOCUS_NONE
	parent_scroll.focus_mode = Control.FOCUS_ALL if parent_active else Control.FOCUS_NONE
	alias_scroll.focus_mode = Control.FOCUS_ALL if alias_active else Control.FOCUS_NONE
	
	if parent_active:
		wiki_scroll.focus_next = parent_scroll.get_path()
		parent_scroll.focus_previous = wiki_scroll.get_path() if wiki_active else $"../MenuMargin/MenuContainer/TabBar".get_path()
		parent_scroll.focus_next = alias_scroll.get_path() if alias_active else wiki_search_ln_edt.get_path()
	elif alias_active:
		wiki_scroll.focus_next = alias_scroll.get_path()
		alias_scroll.focus_previous = wiki_scroll.get_path() if wiki_active else $"../MenuMargin/MenuContainer/TabBar".get_path()
		aliases_scroll_container.focus_next = wiki_search_ln_edt.get_path()
	else:
		wiki_scroll.focus_next = wiki_search_ln_edt.get_path()
	
	if alias_active:
		wiki_search_ln_edt.focus_previous = alias_scroll.get_path()
	elif parent_active:
		wiki_search_ln_edt.focus_previous = parent_scroll.get_path()
	elif wiki_active:
		wiki_search_ln_edt.focus_previous = wiki_scroll.get_path()
	else:
		wiki_search_ln_edt.focus_previous = $"../MenuMargin/MenuContainer/TabBar".get_path()


func search_hydrus_files(tags_array: Array[String], tag_count: int) -> Array[int]:
	if not TagIt.is_connected_to_hydrus():
		return []
	
	var ip_address: String = HydrusWorker.LOCAL_ADDRESS % TagIt.settings.hydrus_port
	var endpoint: String = ip_address.path_join(SEARCH)
	var url = endpoint
	
	#var request_url: String = LOCAL_ADDRESS.format([SingletonManager.TagIt.settings.hydrus_port]) + SEARCH
	
	if not tags_array.is_empty():
		var tags_to_format: String = "["
		#var tag_category := SingletonManager.TagIt.category
		for tag in tags_array:
			var prefix_text: String = ""
			var tag_id: int = TagIt.get_tag_id(tag)
			if 0 < tag_id and TagIt.has_data(tag_id):
				var column: Variant = TagIt.get_tag_data_column(
						tag_id,
						"category_id")
				if column != null:
					prefix_text = TagIt.get_hydrus_category_prefix(
						column)
			if not prefix_text.is_empty():
				prefix_text += ":"
			tags_to_format += "\"" + prefix_text + tag  + "\","
		tags_to_format += "\"system:limit={0}\",".format([str(tag_count)])
		tags_to_format += "\"system:filetype=image,gif\","
		tags_to_format += "\"system:archive\""
		tags_to_format += "]"
		url += tags_to_format.uri_encode() + "&"
	url += "file_sort_type=4"
	hydrus_requester.request(url, hydrus_images.get_hydrus_headers())
	
	var response = await hydrus_requester.request_completed
	
	if int(response[0]) != OK or int(response[1]) != 200:
		SingletonManager.TagIt.log_message(
			"API response was not 0, 200\nResponse: " + str(response[0]) + ", " + str(response[1]),
			SingletonManager.TagIt.LogLevel.WARNING
		)
		return[]
	
	var json = JSON.new()
	json.parse(response[3].get_string_from_utf8())
	var parsed = json.get_data()
	var ids: Array[int] = []
	ids.assign(parsed["file_ids"])
	
	return ids


func get_thumbnails(ids_array: Array) -> void:
	if _loading_thumbnails:
		return
	
	_loading_thumbnails = true
	# http://127.0.0.1:%d/ -> http://127.0.0.1:1234/
	var ip_port: String = HydrusWorker.LOCAL_ADDRESS % SingletonManager.TagIt.settings.hydrus_port
	
	# http://127.0.0.1:1234/ -> http://127.0.0.1:1234/get_files/thumbnail?file_id=%d
	var thumbnail_endpoint: String = ip_port.path_join(THUMBNAILS)
	
	#var url_building: String = LOCAL_ADDRESS.format([SingletonManager.TagIt.settings.hydrus_port]) + THUMBNAILS
	var frames_to_create: Dictionary = {}
	var headers: PackedStringArray = hydrus_images.get_hydrus_headers()
	
	for pic_id in ids_array:
		if TagIt.was_close_signaled():
			break
		var url: String = thumbnail_endpoint % pic_id
		
		hydrus_requester.request(url, headers)
		var response_array = await hydrus_requester.request_completed
		
		if response_array[0] != OK or response_array[1] != 200:
			continue
		
		var _heads: Dictionary = HydrusWorker.parse_hydrus_headers(response_array[2])
		frames_to_create[int(pic_id)] = {
			"data": response_array[3],
			"format": _heads["content-type"].split("/")[1]}
		
	if not TagIt.was_close_signaled():
		hydrus_images.create_frames.emit(frames_to_create)


func set_static_image(img: Texture2D) -> void:
	image_viewer.reset_zoom()
	if image_type == MediaType.GIF:
		if playback_status != MediaStatus.STOPPED:
			gif_player.stop()
			playback_status = MediaStatus.STOPPED
		gif_player = null
	
	if throbber_container.visible:
		hide_throbber()
	
	if img == null:
		image_type = MediaType.NONE
		image_rect.texture = null
		return
	
	image_type = MediaType.IMAGE
	image_rect.texture = img


func set_gif(gif: SpriteFrames) -> void:
	image_viewer.reset_zoom()
	if image_type == MediaType.IMAGE:
		image_rect.texture = null
	
	if playback_status != MediaStatus.STOPPED:
		gif_player.stop()
		playback_status = MediaStatus.STOPPED
	
	if gif == null:
		gif_player.gif = null
		image_type = MediaType.NONE
		return
	
	image_type = MediaType.GIF
	gif_player.gif = gif
	playback_status = MediaStatus.PLAYING
	gif_player.play()
	
	if throbber_container.visible:
		hide_throbber()


func show_spinner() -> void:
	throbber_container.visible = true
	_spinner_tween = create_tween()
	_spinner_tween.set_loops()
	_spinner_tween.tween_property(throbber, ^"radial_initial_angle", 360, 1.5).as_relative()


func hide_throbber() -> void:
	throbber_container.visible = false
	throbber.radial_initial_angle = 0
	if _spinner_tween != null:
		_spinner_tween.kill()
		_spinner_tween = null


func _on_wiki_thumbnail_pressed(thumbnail_id: int, img_idx: int) -> void:
	if _loading_image:
		return
	
	_loading_image = true
	show_spinner()
	var ip_port: String = HydrusWorker.LOCAL_ADDRESS % TagIt.settings.hydrus_port
	var endpoint: String = ip_port.path_join(HYDRUS_FILE_ENDPOINT)
	var url: String = endpoint % thumbnail_id
	
	hydrus_large_image.request(url, hydrus_images.get_hydrus_headers())
	var response: Array = await hydrus_large_image.request_completed
	
	if response[0] != OK or response[1] != 200 or TagIt.was_close_signaled():
		hide_throbber()
		_loading_image = false
		return
	
	var _heads: Dictionary = HydrusWorker.parse_hydrus_headers(response[2])
	hydrus_images.load_full_image.emit(response[3], _heads["content-type"].split("/")[1])
	image_index = img_idx


func _on_wiki_image_loaded(full_image: SpriteFrames, animated: bool) -> void:
	if not animated:
		set_static_image(
				full_image.get_frame_texture(&"default", 0))
	else:
		set_gif(full_image)
	
	_loading_image = false


func _on_wiki_timer_timeout() -> void:
	if not wiki_search_ln_edt.has_focus():
		return
	
	wiki_search_ln_edt.clear_list()
	
	var clean_text: String = wiki_search_ln_edt.text.strip_edges().to_lower()
	var prefix: bool = clean_text.ends_with(DataManager.SEARCH_WILDCARD)
	var suffix: bool = clean_text.begins_with(DataManager.SEARCH_WILDCARD)
	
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
		results = SingletonManager.TagIt.search_for_tag_contains(clean_text, wiki_search_ln_edt.item_limit, true)
	elif suffix:
		results = SingletonManager.TagIt.search_for_tag_suffix(clean_text, wiki_search_ln_edt.item_limit, true)
	else:
		results = SingletonManager.TagIt.search_for_tag_prefix(clean_text, wiki_search_ln_edt.item_limit, true)
	
	var id_results: Array[int] = Array(SingletonManager.TagIt.get_tags_ids(results).values(), TYPE_INT, &"", null)
	
	var tags_with_aliases: Dictionary = SingletonManager.TagIt.get_aliases_consequent_names_from(id_results)
	
	if not results.is_empty():
		for tag in results:
			if tags_with_aliases.has(SingletonManager.TagIt.get_tag_id(tag)):
				wiki_search_ln_edt.add_item(tag, tags_with_aliases[SingletonManager.TagIt.get_tag_id(tag)])
			else:
				wiki_search_ln_edt.add_item(tag)
		wiki_search_ln_edt.show_items()


func _on_play_pressed() -> void:
	match playback_status:
		MediaStatus.PLAYING: # Convert to pause
			playback_status = MediaStatus.PAUSED
			if image_type == MediaType.GIF:
				gif_player.paused = true
		MediaStatus.STOPPED:
			playback_status = MediaStatus.PLAYING
			if image_type == MediaType.GIF:
				if gif_player.paused:
					gif_player.paused = false
				gif_player.play()
		MediaStatus.PAUSED:
			if image_type == MediaType.GIF:
				playback_status = MediaStatus.PLAYING
				gif_player.paused = false


func _on_stop_pressed() -> void:
	if image_type == MediaType.GIF:
		gif_player.stop()
		playback_status = MediaStatus.STOPPED


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		set_process_input(true)
		if image_type == MediaType.GIF:
			if playback_status == MediaStatus.PLAYING and gif_player.paused:
				gif_player.paused = false
	else:
		set_process_input(false)
		if playback_status == MediaStatus.PLAYING:
				gif_player.paused = true


func _on_reload_images_pressed() -> void:
	if not TagIt.settings.load_wiki_images or not TagIt.is_connected_to_hydrus():
		return
	wiki_search_ln_edt.editable = false
	search_btn.disabled = true
	
	thumbnails_scroll_container.clear_gallery()
	var files = await search_hydrus_files(
			Array([_current_wiki_search], TYPE_STRING, &"", null),
			SingletonManager.TagIt.settings.wiki_images)
	get_thumbnails(files)


func _on_wiki_next_image(from: int) -> void:
	var new_index: int = posmod(from + 1, images_container.get_child_count())
	var image_id: int = images_container.get_child(new_index).get_meta(&"image_id", -1)
	if image_id != -1 and new_index != from:
		show_spinner()
		_on_wiki_thumbnail_pressed(image_id, new_index)


func _on_wiki_previous_image(from: int) -> void:
	var new_index: int = posmod(from - 1, images_container.get_child_count())
	var image_id: int = images_container.get_child(new_index).get_meta(&"image_id", -1)
	if image_id != -1 and new_index != from:
		show_spinner()
		_on_wiki_thumbnail_pressed(image_id, new_index)


func _on_wiki_searched(search_text: String) -> void:
	var wiki_search: String = search_text.strip_edges().to_lower()
	_current_wiki_search = wiki_search
	thumbnails_scroll_container.clear_gallery()
	wiki_search_ln_edt.editable = false
	search_btn.disabled = true
	
	var tag_id: int = TagIt.get_tag_id(wiki_search)
	if 0 < tag_id and TagIt.has_tag_data(wiki_search):
		var tag_data: Dictionary = TagIt.get_tag_data(tag_id)
		title_lbl.text = Strings.title_case(tag_data["tag"])
		rtl.text = tag_data["description"]
		cat_lbl.text = SingletonManager.TagIt.get_category_column(tag_data["category"], "name")
		prio_lbl.text = str(tag_data["priority"])
		
		if tag_data["parents"].is_empty():
			parents_container.visible = false
		else:
			var parents: Dictionary = SingletonManager.TagIt.get_tags_name(tag_data["parents"])
			parents_label.text = ", ".join(parents.values())
			parents_container.visible = true
		
		if tag_data["aliases"].is_empty():
			aliases_container.visible = false
		else:
			var aliases: Dictionary = SingletonManager.TagIt.get_tags_name(tag_data["aliases"])
			aliases_label.text = ", ".join(aliases.values())
			aliases_container.visible = true
		
		section_separator.visible = parents_container.visible or aliases_container.visible
		update_focus()
		if TagIt.settings.load_wiki_images and TagIt.is_connected_to_hydrus():
			reload_images_button.disabled = true
			thumbnail_size_changer.disabled = true
			var tags: Array[String] = [wiki_search]
			var files = await search_hydrus_files(
					tags,
					TagIt.settings.wiki_images)
			
			get_thumbnails(files)
		else:
			wiki_search_ln_edt.editable = true
			search_btn.disabled = false
		
	else:
		rtl.clear()
		wiki_search_ln_edt.editable = true
		search_btn.disabled = false
		title_lbl.text = "[ No Wiki Entry ]"
		parents_container.visible = false
		aliases_container.visible = false
		section_separator.visible = false
		cat_lbl.text = "[No Category]"
		prio_lbl.text = "[N/A]"
		update_focus()


func _on_wiki_search_button_pressed() -> void:
	_on_wiki_searched(wiki_search_ln_edt.text)


func _on_esix_wiki_search() -> void:
	var tag: String = wiki_search_ln_edt.text.strip_edges().to_lower()
	if tag.is_empty():
		return
	
	var url: String = ESIX_SEARCH_URL % tag
	OS.shell_open(url)


func _on_thumbnail_size_changed(size_idx: int) -> void:
	SingletonManager.TagIt.settings.wiki_thumbnail_size = size_idx
	match size_idx:
		0:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(100, 100))
		1:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(150, 150))
		2:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(300, 300))
		3:
			thumbnails_scroll_container.set_thumbnail_size(Vector2i(600, 600))


func _on_wiki_frame_created(frames: SpriteFrames, id: int) -> void:
	var texture: Texture2D = frames.get_frame_texture(&"default", 0)
	thumbnails_scroll_container.create_image(texture, id)


func _on_frames_loading_finished() -> void:
	wiki_search_ln_edt.editable = true
	search_btn.disabled = false
	_loading_thumbnails = false


func _on_autofill_toggled(is_toggled: bool) -> void:
	wiki_search_ln_edt.use_timer = is_toggled


func _on_load_images_toggled(is_enabled: bool) -> void:
	images_side.visible = is_enabled
