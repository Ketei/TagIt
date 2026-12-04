class_name AppSettingsRes
extends Resource


signal autofill_toggled(to: bool)
signal use_wiki_images_toggled(to: bool)
signal backup_time_changed(to: int)

const SETTINGS_PATH: String = "user://tagit_settings.tres"

@export var results_per_search: int = 20

@export var default_site: int = -1
@export var use_autofill: bool = true:
	set(u):
		if use_autofill == u:
			return
		use_autofill = u
		autofill_toggled.emit(u)
@export var include_invalid: bool = false
@export var blacklist_removed: bool = false
@export var blacklist_used_suggestions: bool = false
@export var link_to_esix: bool = false
@export var load_wiki_images: bool = false:
	set(l):
		if load_wiki_images == l:
			return
		load_wiki_images = l
		use_wiki_images_toggled.emit(l)
@export var wiki_images: int = 16
@export var wiki_thumbnail_size: int = 1
@export var hydrus_port: int = 0
@export var hydrus_key: String = ""
@export var tag_container_width: float = 630
@export var suggestions_height: float = 444
@export var request_suggestions: bool = false
@export var suggestion_relevancy: int = 45
@export var search_tags_on_esix: bool = false
@export var news_shown: Array[int] = [0,0,0]
@export var projects_version: int = 1
@export var templates_version: int = 1
@export var custom_sorting: Array[Dictionary] = []
@export var backup_frequency: int = 5: # Time in minutes.
	set(b):
		var new_time: int = maxi(0, b)
		if new_time == b:
			return
		
		backup_frequency = new_time
		backup_time_changed.emit(new_time)


static func get_settings() -> AppSettingsRes:
	if FileAccess.file_exists(SETTINGS_PATH):
		var res_preload: Resource = load(SETTINGS_PATH)
		if res_preload is AppSettingsRes:
			return res_preload
	
	var new_settings := AppSettingsRes.new()
	new_settings.projects_version = DataManager.PROJECTS_VERSION
	new_settings.templates_version = DataManager.TEMPLATES_VERSION
	
	return new_settings


func has_valid_hydrus_login() -> bool:
	return 0 < hydrus_port and not hydrus_key.is_empty()


func save() -> void:
	ResourceSaver.save(self, SETTINGS_PATH)
