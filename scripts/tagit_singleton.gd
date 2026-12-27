class_name DataManager
extends Node


signal hydrus_connection_changed(connected: bool)
signal message_logged(msg: String)
signal group_created(group_id: int, group_name: String)
signal group_deleted(group_id: int)
signal category_color_updated(cat_id: int, color: String)
signal category_icon_updated(cat_id: int, icon_id: int)
signal category_deleted(cat_id: int)
signal category_created(category_id: int)
signal tag_deleted(tag_id: int)
signal tag_updated(tag_id: int)
signal tag_created(tag_name: String, tag_id: int)
signal tags_created(tag_names: Array[String])
signal tags_validity_updated(tag_ids: Array[int], valid: bool)
signal website_created(site_id: int, site_name: String)
signal website_updated(site_id: int, data_updated: Dictionary)
signal website_deleted(site_id: int)
signal icon_created(icon_id: int)
signal icon_deleted(icon_id: int)
signal singleton_finished

signal _db_initialized

const APP_CONFIG_PATH: String = "user://config.cfg"
const DATABASE_PATH: String = "user://tag_database.db"
const SEARCH_WILDCARD: String = "*"
const DB_VERSION: int = 7
const PROJECTS_VERSION: int = 4
const TEMPLATES_VERSION: int = 4
const STORAGE_VERSION: int = 9
const TAGIT_VERSION_ARRAY: Array[int] = [3, 8, 1]
const MAX_PARENT_RECURSION: int = 100
const IMAGE_LIMITS: Vector2i = Vector2i(1000, 1000)
const LEV_DISTANCE: float = 0.75
const LEV_LOOP_LIMIT: int = 3000
const INVALID_COLOR: Color = Color(0.859, 0.302, 0.376)
const PREFIX_SEPARATOR: String = "|"

const VALID_APPENDS: Dictionary[String, Array] = {
	"Images": ["jpg", "jpeg", "png", "webp", "gif"],
	"Animated Images": ["gif"]}

enum LogLevel {
	INFO,
	WARNING,
	ERROR,
}

enum SortingType {
	ALPHABETICAL,
	PRIORITY
}

enum SearchMode {
	WILDCARD = -1,
	EXACT = 0,
	ENDS_WITH = 1,
	BEGINS_WITH = 2,
	CONTAINS = 3
}

var _close_signaled: bool = false
var _hydrus_connected: bool = false:
	set(h):
		if h == _hydrus_connected:
			return
		_hydrus_connected = h
		hydrus_connection_changed.emit(h)
var _singleton_working: bool = false

var tag_database: SQLite = null
var icons: Dictionary[int, Dictionary] = {} # id: {name: string, texture: resource}
var icon_category: Dictionary[int, Dictionary] = {} # id: {"icon": 0, "color": "ffffff"}
var loaded_tags: Dictionary[String, int] = {} # Loaded in memory as need quick access. name -> id
var tag_validity_registry: Dictionary[int, bool] = {}
var tags_with_data: Dictionary[String, bool] = {}
var settings: AppSettingsRes = null
var _default_icon_color: Color = Color.WHITE
var splash_node: CanvasLayer = null
var verbose: bool = false

static var _valid_appends: Array[String] = []


static func get_app_config() -> ConfigFile:
	var cfg: ConfigFile = ConfigFile.new()
	var path: String = ProjectSettings.globalize_path(APP_CONFIG_PATH)
	if FileAccess.file_exists(path):
		cfg.load(path)
	return cfg


static func get_valid_append_formats() -> Array[String]:
	if not VALID_APPENDS.is_empty() and _valid_appends.is_empty():
		var formats: Dictionary[String, Variant] = {}
		for type in VALID_APPENDS:
			for format in VALID_APPENDS[type]:
				formats[format] = null
		_valid_appends.assign(formats.keys())
	return _valid_appends.duplicate()


static func is_valid_append_format(format: String) -> bool:
	if not VALID_APPENDS.is_empty() and _valid_appends.is_empty():
		var formats: Dictionary[String, Variant] = {}
		for type in VALID_APPENDS:
			for valid_format in VALID_APPENDS[type]:
				formats[valid_format] = null
		_valid_appends.assign(formats.keys())
	
	return _valid_appends.has(format)


func _ready() -> void:
	_singleton_working = true
	var init_task_id: int = WorkerThreadPool.add_task(_initialize_data_worker)
	await _db_initialized
	WorkerThreadPool.wait_for_task_completion(init_task_id)
	SingletonManager._block_reloads = false
	_singleton_working = false
	if OS.is_stdout_verbose():
		verbose = true
		tag_database.verbosity_level = SQLite.VerbosityLevel.VERBOSE
	else:
		tag_database.verbosity_level = SQLite.VerbosityLevel.NORMAL
	
	singleton_finished.emit()


func is_singleton_ready() -> bool:
	return not _singleton_working


func _initialize_data_worker() -> void:
	settings = AppSettingsRes.get_settings()
	
	if not DirAccess.dir_exists_absolute(TemplateResource.TEMPLATE_PATH.get_base_dir()):
		DirAccess.make_dir_recursive_absolute(TemplateResource.TEMPLATE_PATH.get_base_dir())
	if not DirAccess.dir_exists_absolute("user://templates/thumbnails/"):
		DirAccess.make_dir_absolute("user://templates/thumbnails/")
	
	if not DirAccess.dir_exists_absolute(TagItProjectResource.get_resource_path().get_base_dir()):
		DirAccess.make_dir_recursive_absolute(TagItProjectResource.get_resource_path().get_base_dir())
	
	if not DirAccess.dir_exists_absolute(TagItProjectResource.get_thumbnails_path()):
		DirAccess.make_dir_absolute(TagItProjectResource.get_thumbnails_path())
	
	tag_database = SQLite.new()
	tag_database.verbosity_level = SQLite.VerbosityLevel.QUIET
	tag_database.path = DATABASE_PATH
	tag_database.foreign_keys = true
	
	tag_database.open_db()
	
	# Set pragmas on tag database to improve i/o speed
	tag_database.query("PRAGMA synchronous = NORMAL;")
	tag_database.query("PRAGMA journal_mode = WAL;")
	tag_database.query("PRAGMA temp_store = MEMORY;")
	
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS tags (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				name TEXT NOT NULL COLLATE NOCASE,
				is_valid INTEGER NOT NULL DEFAULT 1);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS icons (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				name TEXT,
				image BLOB);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS prefixes (
				prefix TEXT NOT NULL PRIMARY KEY UNIQUE,
				format TEXT DEFAULT NULL);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS suggestions (
				tag_id INTEGER NOT NULL,
				suggestion_id INTEGER NOT NULL,
				PRIMARY KEY (tag_id, suggestion_id),
				FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (suggestion_id) REFERENCES tags (id));")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS groups (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				name TEXT,
				description TEXT);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS group_suggestions (
				tag_id INTEGER NOT NULL,
				group_id INTEGER NOT NULL,
				PRIMARY KEY (tag_id, group_id),
				FOREIGN KEY (group_id) REFERENCES groups (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS categories (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				icon_id INTEGER DEFAULT 1,
				name TEXT DEFAULT NULL,
				description TEXT DEFAULT NULL,
				icon_color TEXT DEFAULT 'ffffff',
				hydrus_prefix TEXT DEFAULT NULL,
				FOREIGN KEY (icon_id) REFERENCES icons (id) ON DELETE SET DEFAULT ON UPDATE NO ACTION);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS aliases (
				antecedent INTEGER NOT NULL,
				consequent INTEGER NOT NULL,
				PRIMARY KEY (antecedent, consequent),
				FOREIGN KEY (antecedent) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (consequent) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS data (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				tag_id INTEGER NOT NULL,
				category_id INTEGER NOT NULL DEFAULT 1,
				group_id INTEGER DEFAULT NULL,
				description TEXT DEFAULT NULL,
				tooltip TEXT DEFAULT NULL,
				priority INTEGER NOT NULL DEFAULT 0,
				FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET DEFAULT ON UPDATE NO ACTION,
				FOREIGN KEY (group_id) REFERENCES groups (id) ON DELETE SET NULL ON UPDATE NO ACTION);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS _version (
				version INTEGER NOT NULL,
				author TEXT);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS relationships (
				parent INTEGER NOT NULL,
				child INTEGER NOT NULL,
				PRIMARY KEY (parent, child),
				FOREIGN KEY (parent) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (child) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);")
	tag_database.query(
			"CREATE TABLE IF NOT EXISTS sites (
				id INTEGER PRIMARY KEY AUTOINCREMENT,
				name TEXT,
				whitespace TEXT NOT NULL,
				separator TEXT NOT NULL,
				use_prefix INTEGER NOT NULL DEFAULT 0);")

	# Seed defaults safely on first run without duplicating on subsequent runs
	tag_database.query("SELECT 1 FROM _version LIMIT 1;")
	if tag_database.query_result.is_empty():
		tag_database.insert_row("_version", {"version": DB_VERSION, "author": "Ketei"})

	tag_database.query("SELECT 1 FROM icons WHERE id = 1 LIMIT 1;")
	if tag_database.query_result.is_empty():
		tag_database.insert_row(
				"icons",
				{
					"id": 1,
					"name": "generic",
					"image": preload("res://icons/icon_tag_generic.svg").get_image().save_webp_to_buffer()
				})

	tag_database.query("SELECT 1 FROM categories WHERE id = 1 LIMIT 1;")
	if tag_database.query_result.is_empty():
		tag_database.insert_row(
				"categories",
				{
					"id": 1,
					"icon_id": 1,
					"name": "Generic",
					"description": "A category for tags that lacks specificity.",
					"icon_color": "ffffff"})

	var version_row: Array = tag_database.select_rows("_version", "", ["version"])
	var db_version: int = version_row[0]["version"]
	if db_version < DB_VERSION:
		update_tables(db_version)
		tag_database.update_rows("_version", "version = " + str(db_version), {"version": DB_VERSION})
		
	tag_database.query("CREATE INDEX IF NOT EXISTS idx_data_tag_id ON data(tag_id);")
	tag_database.query("CREATE INDEX IF NOT EXISTS idx_tags_name_nocase ON tags(name COLLATE NOCASE);")
	tag_database.query("CREATE INDEX IF NOT EXISTS idx_tags_name_length ON tags(LENGTH(name));")
	tag_database.query("CREATE INDEX IF NOT EXISTS idx_relationships_child ON relationships(child);")
	tag_database.query("CREATE INDEX IF NOT EXISTS idx_suggestions_suggestion_id ON suggestions(suggestion_id);")
	tag_database.query("CREATE INDEX IF NOT EXISTS idx_aliases_consequent ON aliases(consequent);")
	
	# Clean up tags that are not found in any of the reference tables.
	tag_database.query(
		"DELETE FROM tags
		WHERE is_valid != 0
		AND NOT EXISTS (SELECT 1 FROM data WHERE data.tag_id = tags.id)
		AND NOT EXISTS (SELECT 1 FROM relationships WHERE relationships.parent = tags.id)
		AND NOT EXISTS (SELECT 1 FROM relationships WHERE relationships.child = tags.id)
		AND NOT EXISTS (SELECT 1 FROM suggestions WHERE suggestions.tag_id = tags.id)
		AND NOT EXISTS (SELECT 1 FROM suggestions WHERE suggestions.suggestion_id = tags.id)
		AND NOT EXISTS (SELECT 1 FROM aliases WHERE aliases.antecedent = tags.id)
		AND NOT EXISTS (SELECT 1 FROM aliases WHERE aliases.consequent = tags.id)
		AND NOT EXISTS (SELECT 1 FROM group_suggestions WHERE group_suggestions.tag_id = tags.id);")
	
	if settings.projects_version < PROJECTS_VERSION:
		update_projects(settings.projects_version)
		settings.projects_version = PROJECTS_VERSION
	if settings.templates_version < TEMPLATES_VERSION:
		update_templates(settings.templates_version)
		settings.templates_version = TEMPLATES_VERSION
	
	if TagItStorage.get_storage_version() < STORAGE_VERSION:
		update_storage()
	
	var def_color_query: String = "SELECT icon_color FROM categories WHERE id = 1;"
	tag_database.query(def_color_query)
	var query_result: Array = tag_database.query_result
	
	var default_color: String = "ffffff"
	if query_result.is_empty():
		if query_result.size() == 1:
			default_color = query_result[0].get("icon_color", "ffffff")
		else:
			for result in query_result:
				if result.has("icon_color"):
					default_color = result["icon_color"]
					break
	
	_default_icon_color = Color.from_string(default_color, Color.WHITE)
	
	var icon_query: String = "SELECT id, name FROM icons;"
	tag_database.query(icon_query)
	var icon_result: Array = tag_database.query_result
	for icon in icon_result:
		if icon.has("journal_mode"):
			continue
		
		icons[icon["id"]] = {
			"name": icon["name"] if icon["name"] != null else "",
			"texture": null}
	
	var category_query: String = "SELECT id, icon_id, icon_color FROM categories;"
	tag_database.query(category_query)
	var category_result: Array = tag_database.query_result
	
	for category in category_result:
		if category.has("journal_mode"):
			continue
		var id_data: Variant = category.get("icon_id", 1)
		var color_data: Variant = category.get("icon_color", "ffffff")
		
		var id: int = id_data if typeof(id_data) == TYPE_INT else 1
		var color: String = color_data if typeof(color_data) == TYPE_STRING else "ffffff"
		
		icon_category[category["id"]] = {"icon": id, "color": color}
	
	_db_initialized.emit.call_deferred()


func is_connected_to_hydrus() -> bool:
	return _hydrus_connected


func was_close_signaled() -> bool:
	return _close_signaled


# --- Icons ---

func _load_icon_data(id: int) -> void:
	var icon_data: Dictionary = _get_icon_data(id)
	icons[id]["texture"] = icon_data["texture"]


func _get_icon_data(id: int) -> Dictionary: # Maybe integrate up
	var db_data := tag_database.select_rows("icons", "id = " + str(id), ["*"])
	var icon_image: Image = Image.new()
	
	icon_image.load_webp_from_buffer(db_data[0]["image"])
	
	return {
		"name": db_data[0]["name"] if db_data[0]["name"] != null else "",
		"texture": ImageTexture.create_from_image(icon_image)}


func update_projects(from_version: int) -> void:
	var projects: TagItProjectResource = TagItProjectResource.get_projects()
	var current_version: int = from_version
	
	if current_version == 1:
		for project in projects.projects:
			project["_uuid"] = projects.get_new_project_uuid()
			if not project.has("blacklist_groups"):
				project["blacklist_groups"] = PackedInt64Array()
			if not project.has("blacklist_tags"):
				project["blacklist_tags"] = PackedStringArray()
			if 1 < project["alt_lists"].size() and project["alt_lists"][-1]["list"] == null: # Wrong alt list naming
				for project_idx in range(project["alt_lists"].size() - 1):
					project["alt_lists"][project_idx]["name"] = project["alt_lists"][project_idx + 1]["name"]
		current_version += 1
	
	if current_version == 2:
		var new_projects: Array[Dictionary] = []
		
		for project:Dictionary in projects.projects:
			var uuid: String = UUID.generate_new()
			var project_hash: String = uuid.replace("-", "")
			
			var new_file: TagItProject = TagItProject.new()
			var prio_data: Variant = project.get("custom_priorities")
			var blacklist_tags: Variant = project.get("blacklist_tags")
			var blacklist_groups: Variant = project.get("blacklist_groups")
			var tags: Variant = project.get("tags")
			var alts: Variant = project.get("alt_lists")
			var sugg_data: Variant = project.get("suggestions")
			var img_path_data: Variant = project.get("image_path")
			
			var img_file: String = img_path_data if typeof(img_path_data) == TYPE_STRING else ""
			var shared: ProjectList = ProjectList.new()
			new_file.shared_list = shared
			
			new_file.title = project.get("name")
			new_file._uuid = uuid
			
			if not img_file.is_empty() and img_file.is_valid_filename():
				var file_path: String = TagItProjectResource.get_thumbnails_path() + img_file
				if FileAccess.file_exists(file_path):
					if file_path.get_extension() != "webp":
						var new_path: String = file_path.get_basename() + ".webp"
						var img: Image = Image.load_from_file(file_path)
						img.save_webp(new_path)
						file_path = new_path
					
					var image_hash: String = ProjectList.hash_file_bytes(file_path)
					var img_filename: String = image_hash + ".webp"
					
					var path: String = TagItProjectResource.get_resources_path(
						new_file._hash)
					var new_name: String = path.path_join(img_filename)
					var new_thumbnail: String = TagItProjectResource.get_thumbnails_path() + project_hash + ".webp"
					if not DirAccess.dir_exists_absolute(path):
						DirAccess.make_dir_recursive_absolute(path)
					DirAccess.copy_absolute(file_path, new_name)
					DirAccess.rename_absolute(file_path, new_thumbnail)
					shared._project_append = img_filename
			
			if typeof(prio_data) == TYPE_DICTIONARY and not prio_data.is_empty():
				new_file.custom_priorities.assign(prio_data.duplicate(true))
			
			if typeof(blacklist_tags) == TYPE_PACKED_STRING_ARRAY:
				new_file.tag_blacklist.assign(blacklist_tags)
			
			if typeof(blacklist_groups) == TYPE_PACKED_INT64_ARRAY:
				new_file.group_blacklist.assign(blacklist_groups)
			
			if typeof(sugg_data) == TYPE_ARRAY:
				for suggestion in sugg_data:
					if typeof(suggestion) != TYPE_STRING:
						continue
					shared.add_tag_to_suggestions(suggestion)
			
			if typeof(tags) == TYPE_ARRAY:
				for tag in tags:
					if typeof(tag) != TYPE_STRING:
						continue
					shared.add_tag_to_list(tag)
			
			if typeof(alts) == TYPE_ARRAY:
				for alt_list: Dictionary in alts:
					var id: String = alt_list.get("name")
					
					if new_file.lists.has(id):
						var new_id: String = id
						var counter: int = 0
						while new_file.lists.has(new_id):
							counter += 1
							new_id = id + "_" + str(counter)
						id = new_id
					
					var new_list: ProjectList = new_file.new_list(id)
					var tag_data: Variant = alt_list.get("list")
					if typeof(tag_data) == TYPE_ARRAY:
						for alt_tag in tag_data:
							if typeof(alt_tag) != TYPE_STRING:
								continue
							new_list.add_tag_to_list(alt_tag)
			
			var project_path: String = TagItProjectResource.get_resources_path(new_file._hash)
			var full_path: String = TagItProjectResource.get_project_path(new_file._hash)
			
			var new_project: Dictionary[String, Variant] = {
				"_uuid": uuid,
				"uid_hash": new_file._hash,
				"name": new_file.title}
			
			new_projects.append(new_project)
			
			if not DirAccess.dir_exists_absolute(project_path):
				DirAccess.make_dir_recursive_absolute(project_path)
			ResourceSaver.save(new_file, full_path)
			
		projects.projects = new_projects
		current_version += 1
	
	if current_version == 3:
		var fake_time: int = 0
		var new_data: Dictionary[String, Dictionary] = {}
		for project_d:Dictionary in projects.projects:
			fake_time += 1
			var uid_data: Variant = project_d.get("_uuid")
			var uid: String = ""
			if typeof(uid_data) == TYPE_STRING:
				uid = uid_data
			else:
				uid = UUID.generate_new()
			
			var data: Dictionary = project_d.duplicate(true)
			
			data["last_update"] = fake_time
			
			data.erase("_uuid")
			new_data[uid] = data
			
		projects.projects_data = new_data
		projects.projects.clear()
	
	projects.save()


func update_templates(from_version: int) -> void:
	var templates: TemplateResource = TemplateResource.get_templates()
	var current_version: int = from_version
	if current_version == 1:
		for template in templates.templates:
			template["_uuid"] = templates.get_new_template_uuid()
		current_version += 1
	if current_version == 2: # jpg -> webp
		var template_folder: String = TemplateResource.get_thumbnails_folder()
		for template in templates.templates:
			if not template["thumbnail"].is_empty() and template["thumbnail"].get_extension() == "jpg":
				if FileAccess.file_exists(template_folder + template["thumbnail"]):
					var new_file: String = template["thumbnail"].get_basename() + ".webp"
					var img := Image.load_from_file(template_folder + template["thumbnail"])
					OS.move_to_trash(template_folder + template["thumbnail"])
					img.save_webp(template_folder + new_file)
					template["thumbnail"] = new_file
				else:
					template["thumbnail"] = ""
		current_version += 1
	
	if current_version == 3:
		for dict:Dictionary in templates.templates:
			var uid: String = UUID.generate_new()
			var new_template: Dictionary[String, Variant] = {
				"title": dict["title"],
				"description": dict["description"],
				"groups": dict["groups"].duplicate(),
				"tags": dict["tags"].duplicate()}
			templates.template_map[uid] = new_template
			var thumb: String = dict["thumbnail"]
			if not thumb.is_empty():
				var folder: String = TemplateResource.get_thumbnails_folder()
				var full_path: String = folder.path_join(thumb)
				var hash_file: String = uid.replace("-", "") + ".webp"
				var new_full_path: String = folder.path_join(hash_file)
				DirAccess.rename_absolute(full_path, new_full_path)
		current_version += 1
		templates.templates.clear()
	templates.save()


# Incrementally applies updates to the table structure
func update_tables(current_version: int) -> void:
	var update_version: int = current_version
	# Changes in version
	# 1 -> 2:
		# Create colum on "groups" called "hydrus_prefixes"
		# Move data from "hydrus_prefixes" to column "hydrus_prefix"
	if update_version == 1:
		var prefixes: Array = tag_database.select_rows("hydrus_prefixes", "", ["*"])
		
		tag_database.query("PRAGMA table_info(categories);")
		var result: Array = tag_database.query_result
		
		var has_column: bool = false
		for column in result:
			if column["name"] == "hydrus_prefix":
				has_column = true
				break
		
		if not has_column:
			tag_database.query(
					"ALTER TABLE categories ADD COLUMN hydrus_prefix TEXT DEFAULT NULL;")
		
		for h_prefix in prefixes:
			tag_database.update_rows(
					"categories",
					"id = " + str(h_prefix["category_id"]),
					{"hydrus_prefix": h_prefix["prefix"]})
			
		tag_database.drop_table("hydrus_prefixes")
		
		log_silent(
				"Database updated from version 1 to version 2.",
				DataManager.LogLevel.INFO)
		update_version += 1
	# Changes in version 2 -> 3:
	#	Changed group_suggestions to use a composite primary key. As before each tag could only suggest 1 group
	#	Fixed typo on schema creation on suggestions.suggestion_id (INGETER -> INTEGER)
	if update_version == 2:
		# PK to composite PK
		tag_database.query(
			"CREATE TABLE group_suggestions_new (
				tag_id INTEGER NOT NULL,
				group_id INTEGER NOT NULL,
				PRIMARY KEY (tag_id, group_id),
				FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (group_id) REFERENCES groups (id) ON DELETE CASCADE ON UPDATE NO ACTION);")
		tag_database.query(
			"INSERT INTO group_suggestions_new (tag_id, group_id) 
			SELECT tag_id, group_id 
			FROM group_suggestions;")
		tag_database.query("DROP TABLE group_suggestions")
		tag_database.query("ALTER TABLE group_suggestions_new RENAME TO group_suggestions")
		
		# INGETER -> INTEGER
		tag_database.query(
			"CREATE TABLE suggestions_new (
				tag_id INTEGER NOT NULL,
				suggestion_id INTEGER NOT NULL,
				PRIMARY KEY (tag_id, suggestion_id),
				FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
				FOREIGN KEY (suggestion_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);")
		tag_database.query(
			"INSERT INTO suggestions_new (tag_id, suggestion_id) 
			SELECT tag_id, suggestion_id 
			FROM suggestions;")
		tag_database.query("DROP TABLE suggestions;")
		tag_database.query("ALTER TABLE suggestions_new RENAME TO suggestions;")
		
		log_silent(
					"Database updated from version 2 to version 3.",
					DataManager.LogLevel.INFO)
		update_version += 1
	
	# Changes in version 3 -> 4
	# Remove unused table. Used wrong indentation in version 2, causing it to persist
	# Remove duplicate tag entries caused by a bug in versions 3.4.0 and lower.
	if update_version == 3:
		tag_database.query(
				"SELECT name FROM sqlite_master WHERE type='table' AND name='hydrus_prefixes';")
		
		if not tag_database.query_result.is_empty():
			tag_database.drop_table("hydrus_prefixes")
		
		tag_database.query(
			"DELETE FROM tags 
			WHERE rowid NOT IN (
				SELECT MIN(rowid) 
				FROM tags 
				GROUP BY name
			);")
		log_silent(
				"Database updated from version 3 to version 4.",
				DataManager.LogLevel.INFO)
		update_version += 1
	
	# Changes in version 4 -> 5
	# Was using wrong sort algorythm, which caused duplicates again. So running
	# cleaning once more.
	if update_version == 4:
		tag_database.query(
			"DELETE FROM tags 
			WHERE rowid NOT IN (
				SELECT MIN(rowid) 
				FROM tags 
				GROUP BY name
			);")
		log_silent(
				"Database updated from version 4 to version 5.",
				DataManager.LogLevel.INFO)
		update_version += 1
	
	# Changes in version 5 -> 6
	# Added a new column to the sites table "use_prefix" to fix
	# the fact I forgot an option to add prefixes to the generated
	# tags.
	if update_version == 5:
		tag_database.query(
			"ALTER TABLE sites 
			ADD COLUMN use_prefix INTEGER NOT NULL DEFAULT 0;")
		log_silent(
				"Database updated from version 5 to version 6.",
				DataManager.LogLevel.INFO)
		update_version += 1
	
	if update_version == 6:
		# Disable foreign keys outside the transaction so dropping tags does not cascade-delete child rows
		tag_database.query("BEGIN TRANSACTION;")

		# Drop indexes referencing `name` so SQLite allows dropping the column
		tag_database.query("DROP INDEX IF EXISTS idx_tags_name_nocase;")
		tag_database.query("DROP INDEX IF EXISTS idx_tags_name_length;")

		# 1. Add temporary column and copy all existing tag names into it
		tag_database.query("ALTER TABLE tags ADD COLUMN name_temp TEXT;")
		tag_database.query("UPDATE tags SET name_temp = name;")

		# 2. Drop the old case-sensitive column and recreate it with COLLATE NOCASE
		tag_database.query("ALTER TABLE tags DROP COLUMN name;")
		tag_database.query("ALTER TABLE tags ADD COLUMN name TEXT NOT NULL DEFAULT '' COLLATE NOCASE;")

		# 3. Copy the names back and remove the temporary column
		tag_database.query("UPDATE tags SET name = name_temp;")
		tag_database.query("ALTER TABLE tags DROP COLUMN name_temp;")

		# 4. Recreate indexes
		tag_database.query("CREATE INDEX IF NOT EXISTS idx_tags_name_nocase ON tags(name COLLATE NOCASE);")
		tag_database.query("CREATE INDEX IF NOT EXISTS idx_tags_name_length ON tags(LENGTH(name));")

		tag_database.query("COMMIT;")

		log_silent(
				"Database updated from version 6 to version 7.",
				DataManager.LogLevel.INFO)
		update_version += 1


func update_storage() -> void:
	var storage_data: TagItStorage = TagItStorage.get_storage()
	var current_version = storage_data.storage_version
	if current_version == 1:
		const BODY_TYPES: Array[Dictionary] = [
			{
				"id": "fur",
				"properties": ["length", "markings"]
			},
			{
				"id": "scales",
				"properties": ["markings"]},
			{
				"id": "feathers",
				"properties": ["markings"]},
			{
				"id": "exoskeleton",
				"properties": ["markings"]},
			{
				"id": "anus",
				"properties": ["size", "correct", "puffy"]},
			{
				"id": "balls",
				"properties": ["size", "height", "markings", "seam"]},
			{
				"id": "breasts",
				"properties":["size", "markings", "featureless"]
			},
			{
				"id": "ears",
				"properties": ["colors"]
			},
			{
				"id": "eyes",
				"properties": ["hetero", "pupils", "sclera"]},
			{
				"id": "feet",
				"properties": ["type"]},
			{
				"id": "hair",
				"properties":["length"]},
			{
				"id": "hands",
				"properties": ["fing_count", "nail_type",]},
			{
				"id": "horn",
				"properties": ["shape", "texture", "length", "head", "arm", "back", "chest", "chin", "ear", "floating", "jaw", "nose", "shoulder"]},
			{
				"id": "knot",
				"properties": ["size", "multi", "vein"]
			},
			{
				"id": "nipples",
				"properties": ["size", "areola_size", "multi", "height", "dip", "puffy_nipple", "puffy_areola"]
			},
			{
				"id": "penis",
				"properties": ["type",  "size", "is_erect", "correct", "veiny"]},
			{
				"id": "sheath",
				"properties": ["size"]
			},
			{
				"id": "tail",
				"properties": ["type", "size", "length", "shape", "form"]
			},
			{
				"id": "tongue",
				"properties": ["shape"]
			},
			{
				"id": "pussy",
				"properties": [ "type", "size", "shape", "correct"]
			}]
		
		for character in storage_data.characters:
			var target: Dictionary = character["colors"]
			for prop_key in target:
				if not target[prop_key].has("properties"):
					continue
				for subprop in target[prop_key]["properties"]:
					if subprop["index"] == -1:
						if typeof(subprop["value"]) != TYPE_ARRAY:
							subprop["value"] = Array([], TYPE_STRING, &"", null)
						break
			
			for property in BODY_TYPES:
				if target.has(property["id"]):
					var total: int = property["properties"].size() if property.has("properties") else 0
					for property_type in target[property["id"]]["properties"]:
						var prop_idx: int = property_type["index"]
						if prop_idx == -1:
							continue
						elif total <= prop_idx:
							break
						else:
							property_type["id"] = property["properties"][prop_idx]
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 2:
		for character in storage_data.characters:
			if character["colors"].has("eyes") and character["colors"]["eyes"].has("properties"):
				for property in character["colors"]["eyes"]["properties"]:
					if property["index"] < 0 or property["id"] != "pupils":
						continue
					property["value"] = 0 if property["value"] == 4 else property["value"] + 1
			if character["colors"].has("hands") and character["colors"]["hands"].has("properties"):
				for property:Dictionary in character["colors"]["hands"]["properties"]:
					if property["index"] < 0 or property["id"] != "fing_count":
						continue
					property["finger_count"] = property["fing_count"]
					property.erase("fing_count")
					if property["finger_count"]["value"] == 11:
						property["finger_count"]["value"] = -1
					break
				
			if character["colors"].has("pussy"):
				character["colors"]["vulva"] = character["colors"]["pussy"]
				character["colors"].erase("pussy")
				if character["colors"]["vulva"].has("properties"):
					for property in character["colors"]["vulva"]["properties"]:
						if property["index"] < 0:
							continue
						if property["id"] == "shape":
							property["id"] = "innie"
							property["mode"] = TreeItem.CELL_MODE_CHECK
							property["value"] = property["value"] == 0
							break
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 3:
		for character in storage_data.characters:
			if character["traits"].has("Slit") and character["traits"]["Slit"]:
				character["colors"]["genital slit"] = {
					"index": 31,
					"use": true,
					"properties": Array([], TYPE_DICTIONARY, &"", null)}
			
			if character["colors"].has("tail") and character["colors"]["tail"].has("properties"):
				for property in character["colors"]["tail"]["properties"]:
					if property["index"] < 0 or property["id"] != "type":
						continue
					if property["value"] == 4:
						property["value"] = 5
					break
			
			var markings: Array[String] = []
			
			if character["colors"].has("balls") and character["colors"]["balls"].has("properties"):
				for property in character["colors"]["balls"]["properties"]:
					if property["index"] < 0 or property["id"] != "markings":
						continue
					if property["value"]:
						markings.append("ball")
					break
			
			if character["colors"].has("breasts") and character["colors"]["breasts"].has("properties"):
				for property in character["colors"]["breasts"]["properties"]:
					if property["index"] < 0 or property["id"] != "markings":
						continue
					if property["value"]:
						markings.append("breast")
					break
			
			if not markings.is_empty():
				if character["colors"].has("markings") and character["colors"]["markings"].has("properties"):
					character["colors"]["markings"]["properties"].append(
						{
							"index": -10,
							"mode": 0,
							"value": markings})
				else:
					if not character["colors"].has("markings"):
						character["colors"]["markings"] = {
							"index": 22,
							"use": true,
							"properties": Array([], TYPE_DICTIONARY, &"", null)}
					elif not character["colors"]["markings"].has("properties"):
						character["colors"]["markings"]["properties"] = Array(
								[],
								TYPE_DICTIONARY,
								&"",
								null)
					
					character["colors"]["properties"].append(
							{
								"index": -10,
								"mode": 0,
								"value": markings})
			
			
			if character["colors"].has("anus") and character["colors"]["anus"].has("properties"):
				for property in character["colors"]["anus"]["properties"]:
					if property["index"] < 0 or property["id"] != "puffy":
						continue
					if property["value"]:
						character["colors"]["anus"]["properties"].append(
							{
								"index": -16,
								"mode": 0,
								"value": Array(["puffy"], TYPE_STRING, &"", null)})
					break
			
			if character["colors"].has("horn") and character["colors"]["horn"].has("properties"):
				var horn_location: Array[String] = []
				var new_properties: Array[Dictionary] = []
				for property:Dictionary in character["colors"]["horns"]["properties"]:
					if property["index"] < 3:
						new_properties.append(property.duplicate())
					else:
						horn_location.append(property["id"])
				new_properties.append(
						{
							"index": -5,
							"mode": 0,
							"value": horn_location})
				character["colors"]["horn"]["properties"] = new_properties
		
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 4:
		for character in storage_data.characters:
			if character["colors"].has("eyes") and character["colors"]["eyes"].has("properties"):
				for property in character["colors"]["eyes"]["properties"]:
					if property["index"] <= 0 or property["id"] != "pupils":
						continue
					if property["value"] == 0:
						property["value"] = 1
					break
		
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 5:
		const CLOTHING: Array[Dictionary] = [
			{
				"section": "Armwear",
				"tag": "armwear",
				"only_tag": "armwear only",
				"tooltip": "Articles of clothing designed to cover a considerable part of the arm and sometimes the hands.",
				"options": [
					{
						"title": "Arm warmers",
						"tag": "arm warmers"
					},
					{
						"title": "Bridal gauntlets",
						"tag": "bridal gauntlets"
					},
					{
						"title": "Detached sleeves",
						"tag": "detached sleeves"
					},
					{
						"title": "Elbow gloves",
						"tag": "elbow gloves"
					},
					{
						"title": "Fishnet armwear",
						"tag": "fishnet armwear"
					},
					{
						"title": "Wrist warmers",
						"tag": "wrist warmers"
					}
				],
				"score": 10
			},
			{
				"section": "Bottomwear",
				"tag": "bottomwear",
				"only_tag": "bottomwear only",
				"tooltip": "Clothing worn on the lower and outermost part of the body around the pelvic region.",
				"options": [
					{
						"title": "Loincloth",
						"tag": "loincloth"
					},
					{
						"title": "Pants",
						"tag": "pants"
					},
					{
						"title": "Shorts",
						"tag": "shorts"
					},
					{
						"title": "Skirt",
						"tag": "skirt"
					}
				],
				"score": 150
			},
			{
				"section": "Chastity",
				"tag": "chastity device",
				"only_tag": "chastity device only",
				"tooltip": "A lockable BDSM device that limits access to the genitals.",
				"options": [
					{
						"title": "Chastity cage",
						"tag": "chastity cage"
					},
					{
						"title": "Chastity belt",
						"tag": "chastity belt"
					},
					{
						"title": "Chastity bra",
						"tag": "chastity bra"
					}
				],
				"score": 0
			},
			{
				"section": "Collar",
				"tag": "collar",
				"only_tag": "collar only",
				"tooltip": "A device that snaps, buckles, and/or otherwise secures/locks around one's neck.",
				"options": [
					{
						"title": "Chain collar",
						"tag": "chain collar"
					},
					{
						"title": "Frilly collar",
						"tag": "frilly collar"
					},
					{
						"title": "Leather collar",
						"tag": "leather collar"
					},
					{
						"title": "Metal collar",
						"tag": "metal collar"
					},
					{
						"title": "Shock collar",
						"tag": "shock collar"
					},
					{
						"title": "Spiked collar",
						"tag": "spiked collar"
					},
					{
						"title": "Studded collar",
						"tag": "studded collar"
					}
				],
				"score": 0
			},
			{
				"section": "Diaper",
				"tag": "diaper",
				"only_tag": "diaper only",
				"tooltip": "A type of underwear, recognized by its puffed out appearance, that allows one to release waste without the use of a toilet.",
				"options": [
					{
						"title": "Abuniverse",
						"tag": "abuniverse"
					},
					{
						"title": "Cloth diaper",
						"tag": "cloth diaper"
					},
					{
						"title": "Frilly diaper",
						"tag": "frilly diaper"
					},
					{
						"title": "Pull-ups (diaper)",
						"tag": "pull-ups (diaper)"
					}
				],
				"score": 10
			},
			{
				"section": "Eyewear",
				"tag": "eyewear",
				"only_tag": "eyewear only",
				"tooltip": "Items designed to be worn over your eyes, usually to protect them.",
				"options": [
					{
						"title": "Blinders",
						"tag": "blinders"
					},
					{
						"title": "Blindfold",
						"tag": "blindfold"
					},
					{
						"title": "Eye patch",
						"tag": "eye patch"
					},
					{
						"title": "Glasses",
						"tag": "glasses"
					},
					{
						"title": "Goggles",
						"tag": "goggles"
					},
					{
						"title": "Monocle",
						"tag": "monocle"
					},
					{
						"title": "Shutter shades",
						"tag": "shutter shades"
					},
					{
						"title": "Sunglasses",
						"tag": "sunglasses"
					},
					{
						"title": "Visor",
						"tag": "visor"
					}
				],
				"score": 0
			},
			{
				"section": "Footwear",
				"tag": "footwear",
				"only_tag": "footwear only",
				"tooltip": "A clothing item typically worn on the feet",
				"options": [
					{
						"title": "Boots",
						"tag": "boots"
					},
					{
						"title": "Crocs",
						"tag": "crocs"
					},
					{
						"title": "Fishnet footwear",
						"tag": "fishnet footwear"
					},
					{
						"title": "Foot wraps",
						"tag": "foot wraps"
					},
					{
						"title": "High heels",
						"tag": "high heels"
					},
					{
						"title": "Mary janes",
						"tag": "mary janes"
					},
					{
						"title": "Sandals",
						"tag": "sandals"
					},
					{
						"title": "Slippers",
						"tag": "slippers"
					},
					{
						"title": "Sneakers",
						"tag": "sneakers"
					},
					{
						"title": "Socks",
						"tag": "socks"
					}
				],
				"score": 10
			},
			{
				"section": "Handwear",
				"tag": "handwear",
				"only_tag": "handwear only",
				"tooltip": "Clothing that is designed to be worn on hands.",
				"options": [
					{
						"title": "Boxing gloves",
						"tag": "boxing gloves"
					},
					{
						"title": "Fishnet handwear",
						"tag": "fishnet handwear"
					},
					{
						"title": "Gloves",
						"tag": "gloves"
					},
					{
						"title": "Mittens",
						"tag": "mittens"
					},
					{
						"title": "Oven mitts",
						"tag": "oven mitts"
					}
				],
				"score": 10
			},
			{
				"section": "Headwear",
				"tag": "headwear",
				"only_tag": "headwear only",
				"tooltip": "Articles of clothing worn on the head.",
				"options": [
					{
						"title": "Hat",
						"tag": "hat"
					},
					{
						"title": "Hat feather",
						"tag": "hat feather"
					},
					{
						"title": "Headkerchief",
						"tag": "headkerchief"
					},
					{
						"title": "Headscarf",
						"tag": "headscarf"
					},
					{
						"title": "Hood",
						"tag": "hood"
					}
				],
				"score": 10
			},
			{
				"section": "Headgear",
				"tag": "headgear",
				"only_tag": "headgear only",
				"tooltip": "An article of non-clothing headpiece designed to be worn on the head",
				"options": [
					{
						"title": "Crown",
						"tag": "crown"
					},
					{
						"title": "Headset",
						"tag": "headset"
					},
					{
						"title": "Headphones",
						"tag": "headphones"
					},
					{
						"title": "Helmet",
						"tag": "helmet"
					}
				],
				"score": 10
			},
			{
				"section": "Jewelry",
				"tag": "jewelry",
				"only_tag": "jewelry only",
				"tooltip": "Accessories usually worn as vanity objects.",
				"options": [
					{
						"title": "armlet",
						"tag": "armlet"
					},
					{
						"title": "anklet",
						"tag": "anklet"
					},
					{
						"title": "bangle",
						"tag": "bangle",
						"tooltip": "A rigid bracelet or anklet."
					},
					{
						"title": "bracelet",
						"tag": "bracelet"
					},
					{
						"title": "brooch",
						"tag": "brooch"
					},
					{
						"title": "circlet",
						"tag": "circlet"
					},
					{
						"title": "medallion",
						"tag": "medallion"
					},
					{
						"title": "necklace",
						"tag": "necklace"
					},
					{
						"title": "pendant",
						"tag": "pendant"
					},
					{
						"title": "ring (jewelry)",
						"tag": "ring (jewelry)"
					},
					{
						"title": "torc",
						"tag": "torc",
						"tooltip": "A large, single-piece, rigid or stiff neck ring in metal\nThe great majority are open at the front"
					},
					{
						"title": "usekh",
						"tag": "usekh",
						"tooltip": "A type of broad collar or necklace often depicted worn by egyptian gods."
					},
					{
						"title": "pectoral (jewelry)",
						"tag": "pectoral (jewelry)",
						"tooltip": "Egyptian jewelry worn upon the neck or chest.\nUnlike the usekh it doesn't cover fully the shoulders."
					},
					{
						"title": "tribal jewelry",
						"tag": "tribal jewelry"
					}
				],
				"score": 0
			},
			{
				"section": "Legwear",
				"tag": "legwear",
				"only_tag": "legwear only",
				"legwear": "Garments worn on legs",
				"options": [
					{
						"title": "Fishnet legwear",
						"tag": "fishnet legwear"
					},
					{
						"title": "Knee highs",
						"tag": "knee highs"
					},
					{
						"title": "Leggings",
						"tag": "leggings"
					},
					{
						"title": "Leg warmers",
						"tag": "leg warmers"
					},
					{
						"title": "Leg wraps",
						"tag": "leg wraps"
					},
					{
						"title": "Pantyhose",
						"tag": "pantyhose"
					},
					{
						"title": "Stockings",
						"tag": "stockings"
					},
					{
						"title": "Tights",
						"tag": "tights"
					},
					{
						"title": "Thigh highs",
						"tag": "thigh highs"
					}
				],
				"score": 10
			},
			{
				"section": "Tail Accessory",
				"tag": "tail accessory",
				"only_tag": "accessories only",
				"tooltip": "Decorative accessory placed on tail",
				"options": [
					{
						"title": "Tail bag",
						"tag": "tail bag"
					},
					{
						"title": "Tailband",
						"tag": "tailband"
					},
					{
						"title": "Tail bell",
						"tag": "tail bell"
					},
					{
						"title": "Tail belt",
						"tag": "tail belt"
					},
					{
						"title": "Tail collar",
						"tag": "tail collar"
					},
					{
						"title": "Tail garter",
						"tag": "tail garter"
					},
					{
						"title": "Tail ornament",
						"tag": "tail ornament"
					},
					{
						"title": "Tail ribbon",
						"tag": "tail ribbon"
					}
				],
				"score": 0
			},
			{
				"section": "Tail Jewelry",
				"tag": "tail jewelry",
				"only_tag": "jewelry only",
				"tooltip": "Jewelry that is placed on the tail",
				"options": [
					{
						"title": "Tail bangle",
						"tag": "tail bangle",
						"tooltip": "A rigid ring worn on the tail."
					},
					{
						"title": "Tail bracelet",
						"tag": "tail bracelet"
					},
					{
						"title": "Tail ring",
						"tag": "tail ring"
					},
					{
						"title": "Tail ring (piercing)",
						"tag": "tail ring (piercing)"
					}
				],
				"score": 0
			},
			{
				"section": "Tailwear",
				"tag": "tail clothing",
				"only_tag": "",
				"tooltip": "Clothing designed to be worn on the tail",
				"options": [
					{
						"title": "Fishnet Tailwear",
						"tag": "fishnet tailwear"
					},
					{
						"title": "Tail sleeve",
						"tag": "tail sleeve"
					},
					{
						"title": "Tail stocking",
						"tag": "tail stocking"
					},
					{
						"title": "Tail warmer",
						"tag": "tail warmer"
					}
				],
				"score": 10
			},
			{
				"section": "Topwear",
				"tag": "topwear",
				"only_tag": "topwear only",
				"tooltip": "A garment that covers the upper body.",
				"options": [
					{
						"title": "Coat",
						"tag": "coat"
					},
					{
						"title": "Jacket",
						"tag": "jacket"
					},
					{
						"title": "Shirt",
						"tag": "shirt"
					},
					{
						"title": "Sweater",
						"tag": "sweater"
					},
					{
						"title": "Vest",
						"tag": "vest"
					}
				],
				"score": 150
			},
			{
				"section": "Underwear",
				"tag": "underwear",
				"only_tag": "underwear only",
				"tooltip": "Clothing designed to be worn underneath other clothing",
				"options": [
					{
						"title": "Boxer briefs",
						"tag": "boxer briefs"
					},
					{
						"title": "Boxers (clothing)",
						"tag": "boxers (clothing)"
					},
					{
						"title": "Boy shorts",
						"tag": "boy shorts"
					},
					{
						"title": "Bra",
						"tag": "bra"
					},
					{
						"title": "Briefs",
						"tag": "briefs"
					},
					{
						"title": "Jockstrap",
						"tag": "jockstrap"
					},
					{
						"title": "Lingerie",
						"tag": "lingerie"
					},
					{
						"title": "Panties",
						"tag": "panties"
					},
					{
						"title": "Thong",
						"tag": "thong"
					}
				],
				"score": 50
			}
		]
		# Mapping the title -> ID
		var id_map: Dictionary = {}
		var trait_map: Dictionary = {}
		for clothing_section in CLOTHING:
			var options: Dictionary = {}
			for option in clothing_section["options"]:
				options[option["title"]] = option["tag"]
			id_map[clothing_section["section"]] = {
				"id": clothing_section["tag"],
				"options": options.duplicate()}
		
		for trait_section in TagItWizard.BODY_TRAITS:
			trait_map[trait_section["title"]] = trait_section["tag"]
		
		for character in storage_data.characters:
			var fixed_traits: Dictionary = {}
			for trait_key in character["traits"]:
				if not trait_map.has(trait_key):
					continue
				fixed_traits[trait_map[trait_key]] = character["traits"][trait_key]
			character["traits"] = fixed_traits
		
		for character in storage_data.characters:
			var new_apparel: Dictionary = {}
			
			for title in character["apparel"]:
				if not id_map.has(title):
					continue
				
				var subtypes: Dictionary = {}
				
				for sub_title in character["apparel"][title]["subtypes"]:
					subtypes[id_map[title]["options"][sub_title]] = character["apparel"][title]["subtypes"][sub_title]
				
				var new_structure: Dictionary = {
					"active": character["apparel"][title]["active"],
					"subtypes": subtypes.duplicate()}
				
				new_apparel[id_map[title]["id"]] = new_structure.duplicate()
				
			character["apparel"] = new_apparel.duplicate()
		
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 6:
		for character:Dictionary in storage_data.characters:
			if character.has("gender") and typeof(character["gender"]) in [TYPE_INT, TYPE_FLOAT]:
				match int(character["gender"]):
					0:
						character["gender"] = "male"
					1:
						character["gender"] = "female"
					2:
						character["gender"] = "ambiguous_gender"
					3:
						character["gender"] = "andro"
					4:
						character["gender"] = "gyno"
					5:
						character["gender"] = "herm"
					6:
						character["gender"] = "male_herm"
					_:
						character["gender"] = "male"
			
			if character.has("gender_lore") and typeof(character["gender_lore"]) in [TYPE_INT, TYPE_FLOAT]:
				match int(character["gender_lore"]):
					0:
						character["gender_lore"] = ""
					1:
						character["gender_lore"] = "male"
					2:
						character["gender_lore"] = "female"
					3:
						character["gender_lore"] = ""
					4:
						character["gender_lore"] = "andro"
					5:
						character["gender_lore"] = "gyno"
					6:
						character["gender_lore"] = "herm"
					7:
						character["gender_lore"] = "male_herm"
					_:
						character["gender_lore"] = ""
			
			if character.has("age") and typeof(character["age"]) in [TYPE_INT, TYPE_FLOAT]:
				match int(character["age"]):
					0:
						character["age"] = "baby"
					1:
						character["age"] = "toddler"
					2:
						character["age"] = "child"
					3:
						character["age"] = "adolescent"
					4:
						character["age"] = "adult"
					5:
						character["age"] = "mature"
					6:
						character["age"] = "elder"
					_:
						character["age"] = "adult"
			
			if character.has("age_lore") and typeof(character["age_lore"]) in [TYPE_INT, TYPE_FLOAT]:
				match int(character["age_lore"]):
					0:
						character["age_lore"] = ""
					1:
						character["age_lore"] = "baby"
					2:
						character["age_lore"] = "toddler"
					3:
						character["age_lore"] = "child"
					4:
						character["age_lore"] = "adolescent"
					5:
						character["age_lore"] = "adult"
					6:
						character["age_lore"] = "mature"
					7:
						character["age_lore"] = "elder"
					_:
						character["age_lore"] = ""
			
			if character.has("body") and typeof(character["body"]) in [TYPE_INT, TYPE_FLOAT]:
				match int(character["body"]):
					0:
						character["body"] = "anthro"
					1:
						character["body"] = "semi_anthro"
					2:
						character["body"] = "semi_feral"
					3:
						character["body"] = "feral"
					4:
						character["body"] = "human"
					5:
						character["body"] = "human_like"
					6:
						character["body"] = "taur"
					_:
						character["body"] = "anthro"
		
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 7:
		for character:Dictionary in storage_data.characters:
			var char_id: String = character["tag"]
			storage_data.character_map[char_id] = character
		storage_data.characters.clear()
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	if current_version == 8:
		var new_characters: Dictionary[String, Dictionary] = WizardBodyData.convert_properties(
				storage_data.character_map)
		
		for character_id in new_characters:
			# Old data:
			# { "item": "active": true, "subtypes": {"sub": true} }
			var apparel_dict: Dictionary = new_characters[character_id].get("apparel", DictUtils.EMPTY)
			# New data:
			# { "item": {"sub": true} }
			var new_apparel: Dictionary[String, Dictionary] = {}
			for apparel_item in apparel_dict:
				var target_dict: Dictionary = apparel_dict[apparel_item]
				if target_dict.has("active"): # Old data contains non-enabled too
					if not target_dict["active"]:
						continue
				
				var sub_types: Dictionary[String, bool] = {}
				# Subtypes has the desired format but we only add the enabled
				# ones
				if target_dict.has("subtypes"):
					# {"a": true, "b": false, "c": false, "d": true, ... }
					var ap: Dictionary = target_dict["subtypes"]
					for ap_subtype in ap:
						if ap[ap_subtype]: # Only add the enabled ones
							sub_types[ap_subtype] = true
				new_apparel[apparel_item] = sub_types
			new_characters[character_id]["apparel"] = new_apparel
		
		storage_data.character_map = new_characters
		current_version += 1
		log_message(
			"[TagIt] Data storage upgraded to version " + str(current_version),
			LogLevel.INFO)
	
	storage_data.storage_version = STORAGE_VERSION
	storage_data.save()
	log_message(
			"[TagIt] Data storage has been updated to the latest version",
			LogLevel.INFO)


# Ensures that all required tables exist. Only checks for tables, not columns.
func verify_db_tables(tables: Array) -> void:
	const required_tables: Dictionary = {
		"tags": {
			"id": {"data_type": "int", "auto_increment": true, "not_null": true, "primary_key": true, "unique": true},
			"name": {"data_type": "text", "not_null": true},
			"is_valid": {"data_type": "int", "not_null": true, "default": 1}},
		"icons": {
			"id": {"data_type": "int", "primary_key": true, "not_null": true, "auto_increment": true, "unique": true},
			"name": {"data_type": "text"},
			"image": {"data_type": "blob"}},
		"prefixes": {
			"prefix": {"data_type": "text", "primary_key": true, "not_null": true, "unique": true},
			"format": {"data_type": "text"}},
		"suggestions": "CREATE TABLE suggestions ( 
					tag_id INTEGER NOT NULL, 
					suggestion_id INTEGER NOT NULL, 
					PRIMARY KEY (tag_id, suggestion_id), 
					FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION, 
					FOREIGN KEY (suggestion_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);",
		"group_suggestions": "CREATE TABLE group_suggestions (
					tag_id INTEGER NOT NULL,
					group_id INTEGER NOT NULL,
					PRIMARY KEY (tag_id, group_id),
					FOREIGN KEY (group_id) REFERENCES groups (id) ON DELETE CASCADE ON UPDATE NO ACTION,
					FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);",
		"categories": "CREATE TABLE categories ( 
					id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
					icon_id INTEGER DEFAULT 1,
					name TEXT DEFAULT NULL,
					description TEXT DEFAULT NULL,
					icon_color TEXT DEFAULT 'ffffff',
					hydrus_prefix TEXT DEFAULT NULL,
					FOREIGN KEY (icon_id) REFERENCES icons (id) ON DELETE SET DEFAULT ON UPDATE NO ACTION);",
		"groups": {
			"id": {"data_type": "int", "primary_key": true, "not_null": true, "auto_increment": true, "unique": true},
			"name": {"data_type": "text"}, 
			"description": {"data_type": "text"}},
		"aliases": "CREATE TABLE aliases (
					antecedent INTEGER NOT NULL,
					consequent INTEGER NOT NULL,
					PRIMARY KEY (antecedent, consequent),
					FOREIGN KEY (antecedent) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
					FOREIGN KEY (consequent) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);",
		"data": "CREATE TABLE data ( 
					id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, 
					tag_id INTEGER NOT NULL, 
					category_id INTEGER NOT NULL DEFAULT 1, 
					group_id INTEGER DEFAULT NULL,
					description TEXT DEFAULT NULL,
					tooltip TEXT DEFAULT NULL,
					priority INTEGER NOT NULL DEFAULT 0,
					FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION,
					FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET DEFAULT ON UPDATE NO ACTION,
					FOREIGN KEY (group_id) REFERENCES groups (id) ON DELETE SET NULL ON UPDATE NO ACTION);",
		"_version": {
			"version": {"data_type": "int", "not_null": true},#, "primary_key": true},
			"author": {"data_type": "text"}},
		"relationships": "CREATE TABLE relationships ( 
				parent INTEGER NOT NULL, 
				child INTEGER NOT NULL, 
				PRIMARY KEY (parent, child), 
				FOREIGN KEY (parent) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION, 
				FOREIGN KEY (child) REFERENCES tags (id) ON DELETE CASCADE ON UPDATE NO ACTION);",
		"sites": {
			"id": {"data_type": "int", "primary_key": true, "not_null": true, "auto_increment": true, "unique": true},
			"name": {"data_type": "text"},
			"whitespace": {"data_type": "text", "not_null": true},
			"separator": {"data_type": "text", "not_null": true},
			"use_prefix": {"data_type": "int", "not_null": true, "default": 0}}
		}
	
	var existing_tables: Array[String] = []
	
	for table in tables:
		existing_tables.append(table["name"])
	
	var missing_tables: Array = []
	
	for item in required_tables.keys():
		if not existing_tables.has(item):
			missing_tables.append(item)
	
	if not missing_tables.is_empty():
		for table in missing_tables:
			log_silent(
					str("Table \" ", table, "\" is missing, recreating."),
					DataManager.LogLevel.WARNING)
			if typeof(required_tables[table]) == TYPE_DICTIONARY:
				tag_database.create_table(table, required_tables[table])
			elif typeof(required_tables[table]) == TYPE_STRING:
				tag_database.query(required_tables[table])
			else:
				log_silent("Error creating table.", DataManager.LogLevel.ERROR)
				quit_request()
				break
			
			if table == "icons":
				tag_database.insert_rows(
						"icons",
						[
							{
								"id": 1,
								"name": "generic",
								"image": preload("res://icons/icon_tag_generic.svg").get_image().save_webp_to_buffer()
							}
						])
			elif table == "_version":
				tag_database.insert_row("_version", {"version": DB_VERSION, "author": "Ketei"})
			elif table == "categories":
				tag_database.insert_row(
						"categories",
						{
							"id": 1,
							"icon_id": 1,
							"name": "Generic",
							"description": "A category for tags that lacks specificity.",
							"icon_color": "ffffff"})


func get_icon_name(icon_id: int) -> String:
	return icons[icon_id]["name"]


func get_icon_names() -> Array[String]:
	var names: Array[String] = []
	for icon_id in icons:
		names.append(icons[icon_id]["name"])
	return names


func get_category_icon_color(category_id: int) -> Color:
	if category_id == 1:
		return _default_icon_color
	
	if icon_category.has(category_id):
		var col: Color = Color.from_string(icon_category[category_id]["color"], _default_icon_color)
		return col
	
	var result := tag_database.select_rows("categories", "id = " + str(category_id), ["icon_color"])
	if result.is_empty():
		log_message(
				str("Category ", category_id, " could not be fould."),
				LogLevel.ERROR)
		return "ffffff"
	
	return Color.from_string(result[0]["icon_color"], Color.WHITE)


func get_category_icon_id(category_id: int) ->int:
	var result := tag_database.select_rows("categories", "id = " + str(category_id), ["icon_id"])
	if result.is_empty():
		log_message(
				str("Category ", category_id, " could not be fould."),
				LogLevel.ERROR)
		return 1
	return result[0]["icon_id"]


func get_icon_texture(id: int) -> Texture2D:
	if not icons.has(id):
		return null
	var data: Dictionary = icons[id]
	var texture: Texture2D = data["texture"]
	if texture == null:
		_load_icon_data(id)
	return data["texture"]


func get_icon_of_category(category: int) -> Texture2D:
	if not icon_category.has(category):
		return null
	
	return get_icon_texture(icon_category[category]["icon"])

# --- Groups ---

func get_tag_groups() -> Dictionary:
	var groups: Dictionary = {}
	var group_query: String = "SELECT * FROM groups;"
	tag_database.query(group_query)
	var query_res: Array = tag_database.query_result
	for group in query_res:
		if group.has("journal_mode"):
			continue
		groups[group["id"]] = {
			"name": group["name"] if group["name"] != null else "",
			"description": group["description"] if group["description"] != null else ""}
	return groups


func get_tag_group_cell(group_id: int, column_id: String) -> Variant:
	var cell: Array = tag_database.select_rows(
			"groups",
			"id = " + str(group_id),
			[column_id])
	if cell.is_empty():
		return null
	else:
		return cell[0][column_id]


func remove_tag_group(group_id: int) -> void:
	tag_database.delete_rows("groups", "id = " + str(group_id))
	group_deleted.emit(group_id)


func get_tag_group_data(group_id: int) -> Dictionary:
	var data := tag_database.select_rows("groups", "id = " + str(group_id), ["*"])
	
	var group_data: Dictionary = {
		"name": data[0]["name"] if data[0]["name"] != null else "",
		"description": data[0]["description"] if data[0]["description"] != null else ""}
	
	return group_data


func create_tag_group(group_name: String, group_desc: String) -> int:
	tag_database.insert_row(
			"groups",
			{"name": group_name, "description": group_desc})
	var row: int = tag_database.last_insert_rowid
	group_created.emit(row, group_name)
	return row


func add_group_suggestions(tag: int, groups: Array[int]) -> void:
	var new_cells: Array[Dictionary] = []
	var existing_groups: Array[int] = []
	
	tag_database.query("SELECT group_id FROM group_suggestions WHERE tag_id = " + str(tag) + ";")
	
	for existing in tag_database.query_result:
		existing_groups.append(existing["group_id"])
	
	existing_groups.sort()
	
	for group in groups:
		if Arrays.binary_search(existing_groups, group) == -1:
			new_cells.append({"tag_id": tag, "group_id": group})
	
	tag_database.insert_rows("group_suggestions", new_cells)


func remove_group_suggestions(from_tag: int, groups: Array[int]) -> void:
	var groups_string: String = "(" + ", ".join(groups) + ")"
	tag_database.query("DELETE FROM group_suggestions WHERE tag_id = " + str(from_tag) + " AND group_id IN " + groups_string + ";")


func remove_all_group_suggestions(from_tag: int) -> void:
	tag_database.delete_rows("group_suggestions", "tag_id = " + str(from_tag))


func get_groups_and_tags(groups: Array[int]) -> Dictionary[int, Dictionary]:
	if groups.is_empty():
		return {}
	# group_id: group_name, tags:
	var prompt_string: String = "(" + ", ".join(groups) + ")"
	var all_dict: Dictionary[int, Dictionary] = {}
	
	for group_data in tag_database.select_rows("groups", "id IN " + prompt_string, ["id", "name"]):
		all_dict[group_data["id"]] = {
				"group_name": group_data["name"],
				"tags": DictUtils.create_typed(TYPE_INT, TYPE_STRING)}
	
	tag_database.query(
		"SELECT data.tag_id, data.group_id, tags.name 
		FROM data 
		LEFT JOIN tags ON data.tag_id = tags.id 
		WHERE data.group_id IN " + prompt_string + ";")
	
	for result in tag_database.query_result:
		var tags_dict: Dictionary = all_dict[result["group_id"]]["tags"]
		tags_dict[result["tag_id"]] = result["name"]
	
	return all_dict


# --- Aliases ---

func add_alias(from: String, to: String) -> void:
	var from_id: int = get_tag_id(from) if has_tag(from) else 0
	var to_id: int = get_tag_id(to) if has_tag(to) else 0
	
	if from_id != 0 and to_id != 0:
		tag_database.query("SELECT * FROM aliases WHERE antecedent = " + str(to_id) + " AND consequent = " + str(from_id) + ";")
		if not tag_database.query_result.is_empty():
			log_message(
					str("Circular aliasing detected: ", from, " -> ", to, " -> ", from,".\n Can't register new alias."),
					LogLevel.ERROR)
			return
	
	if from_id == 0:
		create_empty_tag(from)
		from_id = get_tag_id(from)
	if to_id == 0:
		create_empty_tag(to)
		to_id = get_tag_id(to)
	
	tag_database.update_rows("aliases", "consequent = " + str(from_id), {"consequent": to_id})
	
	tag_database.insert_row("aliases", {"antecedent": from_id, "consequent": to_id})


func add_aliases(from: Array[String], to: String) -> void:
	if from.is_empty():
		return
	var new_tags: Array[String] = []
	var consequent_id: int = 0
	var new_rows: Array[Dictionary] = []
	
	var tags_to_check: Array[String] = from.duplicate()
	if not tags_to_check.has(to):
		tags_to_check.append(to)
	
	var existing_map: Dictionary[String, bool] = has_tags(tags_to_check)
	for tag: String in existing_map:
		if not existing_map[tag]:
			new_tags.append(tag)
	
	if not new_tags.is_empty():
		create_empty_tags(new_tags, true)
	
	consequent_id = get_tag_id(to)
	
	var from_ids: Array[int] = Array(get_tags_ids(from).values(), TYPE_INT, &"", null)
	
	if from_ids.is_empty():
		return
	
	var from_string = "(" + ",".join(from_ids) + ")"
	
	var existing_aliases: Array[int] = []
	tag_database.query(
			"SELECT antecedent FROM aliases WHERE consequent = " + str(consequent_id) +\
			" AND antecedent in " + from_string + ";")
	for result in tag_database.query_result:
		existing_aliases.append(result["antecedent"])
	existing_aliases.sort()
	
	for from_id in from_ids:
		if Arrays.binary_search(existing_aliases, from_id) == -1:
			new_rows.append(
					{
						"antecedent": from_id,
						"consequent": consequent_id})
	
	if not new_rows.is_empty():
		tag_database.insert_rows("aliases", new_rows)


func has_alias(tag: int) -> bool:
	return not tag_database.select_rows("aliases", "antecedent = " + str(tag), ["*"]).is_empty()


func get_alias(tag_id: int) -> int:
	return tag_database.select_rows("aliases", "antecedent = " + str(tag_id), ["consequent"])[0]["consequent"]


func get_alias_name(from: String) -> String:
	var tag_id: int = get_tag_id(from)
	tag_database.query(
			"SELECT tags.name 
			FROM aliases 
			JOIN tags ON tags.id = aliases.consequent 
			WHERE aliases.antecedent = " + str(tag_id) + ";")
	if tag_database.query_result.is_empty():
		return from
	else:
		return tag_database.query_result[0]["name"]


func remove_alias(tag_id: int) -> void:
	tag_database.delete_rows("aliases", "antecedent = " + str(tag_id))


func remove_aliases_to(to_alias: int) -> void:
	tag_database.delete_rows("aliases", "consequent = " + str(to_alias))


func remove_aliases(from: Array[int]) -> void:
	var from_string: String = "(" + ", ".join(from) + ")"
	tag_database.query("DELETE FROM aliases WHERE antecedent IN " + from_string + ";")


func get_aliases_to(tag_id: int) -> Array[int]:
	var from_tag: Array[int] = []
	for alias in tag_database.select_rows("aliases", "consequent = " + str(tag_id), ["antecedent"]):
		from_tag.append(alias["antecedent"])
	return from_tag


func get_aliases_consequent_names_from(tag_ids: Array[int]) -> Dictionary[int, String]:
	var exisiting_aliases: Dictionary[int, String] = {}
	var promt_search: String = "(" + ",".join(tag_ids) + ")"
	
	tag_database.query(
			"SELECT aliases.antecedent AS antecedent_id, tags.name AS consequent_name 
			FROM aliases 
			JOIN tags ON aliases.consequent = tags.id 
			WHERE aliases.antecedent IN " + promt_search + ";")
	
	for result in tag_database.query_result:
		exisiting_aliases[result["antecedent_id"]] = result["consequent_name"]
	
	return exisiting_aliases


func get_alias_consequents(antecedents: Array[int]) -> Dictionary[int, int]:
	var result_dict: Dictionary[int, int] = {}
	if antecedents.is_empty():
		return result_dict

	var placeholders: PackedStringArray = []
	placeholders.resize(antecedents.size())
	placeholders.fill("?")

	var query: String = "
		SELECT antecedent, consequent 
		FROM aliases 
		WHERE antecedent IN (" + ", ".join(placeholders) + ");"
	tag_database.query_with_bindings(query, antecedents)

	for row in tag_database.query_result:
		result_dict[row["antecedent"]] = row["consequent"]

	return result_dict


func get_aliases_for_tags(tag_names: Array[String]) -> Dictionary[String, String]:
	var result_map: Dictionary[String, String] = {}
	if tag_names.is_empty():
		return result_map
	
	var clean_names: Array[String] = []
	var seen: Dictionary[String, bool] = {}
	var input_lookup: Dictionary[String, String] = {}
	
	for raw_name: String in tag_names:
		var clean_name: String = raw_name.strip_edges().to_lower()
		if clean_name.is_empty() or seen.has(clean_name):
			continue
		seen[clean_name] = true
		clean_names.append(clean_name)
		input_lookup[clean_name] = raw_name
	
	if clean_names.is_empty():
		return result_map
	
	var placeholders: Array[String] = []
	placeholders.resize(clean_names.size())
	placeholders.fill("?")
	
	var query: String = """
		SELECT antecedent_tag.name AS antecedent_name, consequent_tag.name AS consequent_name
		FROM tags AS antecedent_tag
		INNER JOIN aliases AS a ON a.antecedent = antecedent_tag.id
		INNER JOIN tags AS consequent_tag ON consequent_tag.id = a.consequent
		WHERE antecedent_tag.name IN (%s);
	""" % ", ".join(placeholders)
	
	tag_database.query_with_bindings(query, clean_names)
	
	for row: Dictionary in tag_database.query_result:
		var db_antecedent: String = str(row["antecedent_name"]).strip_edges().to_lower()
		var consequent_name: String = str(row["consequent_name"])
		if input_lookup.has(db_antecedent):
			result_map[input_lookup[db_antecedent]] = consequent_name
	
	return result_map


func is_name_aliased(from: String, to: String) -> bool:
	if not has_tag(from) or not has_tag(to):
		return false
	
	var from_id: int = get_tag_id(from)
	var to_id: int = get_tag_id(to)
	
	tag_database.query("SELECT antecedent FROM aliases WHERE antecedent = " + str(from_id) + " AND consequent = " + str(to_id) + ";")
	
	return not tag_database.query_result.is_empty()


func get_all_alias_names() -> Dictionary:
	var all_aliases: Dictionary = {}
	
	tag_database.query(
		"SELECT a_tag.name AS from_tag, c_tag.name AS to_tag 
		FROM aliases 
		JOIN tags a_tag ON a_tag.id = aliases.antecedent 
		JOIN tags c_tag ON c_tag.id = aliases.consequent")
	
	for alias in tag_database.query_result:
		if not all_aliases.has(alias["to_tag"]):
			all_aliases[alias["to_tag"]] = Array([], TYPE_STRING, &"", null)
		all_aliases[alias["to_tag"]].append(alias["from_tag"])
	
	return all_aliases


func search_alias(tag_id: int) -> Dictionary:
	var aliases_found: Dictionary = {}
	tag_database.query(
		"SELECT a_tag.name AS from_tag, c_tag.name AS to_tag 
		FROM aliases 
		JOIN tags a_tag ON a_tag.id = aliases.antecedent 
		JOIN tags c_tag ON c_tag.id = aliases.consequent 
		WHERE antecedent = " + str(tag_id) +\
		" OR consequent = " + str(tag_id) + ";")
	for alias in tag_database.query_result:
		if not aliases_found.has(alias["to_tag"]):
			aliases_found[alias["to_tag"]] = Array([], TYPE_STRING, &"", null)
		aliases_found[alias["to_tag"]].append(alias["from_tag"])
	return aliases_found


func search_aliases(tags: Array[int]) -> Dictionary:
	var query_ids: String = "(" + ", ".join(tags) + ")"
	var aliases_found: Dictionary = {}
	tag_database.query(
		"SELECT a_tag.name AS from_tag, c_tag.name AS to_tag 
		FROM aliases 
		JOIN tags a_tag ON a_tag.id = aliases.antecedent 
		JOIN tags c_tag ON c_tag.id = aliases.consequent 
		WHERE antecedent in " + query_ids +\
		" OR consequent in " + query_ids + ";")
	for alias in tag_database.query_result:
		if not aliases_found.has(alias["to_tag"]):
			aliases_found[alias["to_tag"]] = Array([], TYPE_STRING, &"", null)
		aliases_found[alias["to_tag"]].append(alias["from_tag"])
	return aliases_found


# --- Categories ---

func get_categories() -> Dictionary:
	var all_cats: Dictionary = {}
	
	var categories_query: String = "SELECT * FROM categories;"
	tag_database.query(categories_query)
	var result: Array = tag_database.query_result
	for category in result:
		if category.has("journal_mode"):
			continue
		all_cats[category["id"]] = {
		"name": category["name"] if category["name"] != null else "",
		"description": category["description"] if category["description"] != null else "",
		"icon_color": category["icon_color"] if category["icon_color"] != null else "ffffff",
		"icon_id": category["icon_id"]}
	
	return all_cats


func get_category_data(category_id: int) -> Dictionary:
	var data := tag_database.select_rows("categories", "id = " + str(category_id), ["*"])
	var cat_data: Dictionary = {
		"name": data[0]["name"] if data[0]["name"] != null else "",
		"description": data[0]["description"] if data[0]["description"] != null else "",
		"icon_color": data[0]["icon_color"] if data[0]["icon_color"] != null else "ffffff",
		"icon_id": data[0]["icon_id"]}
	return cat_data
	

func get_category_column(category_id: int, column: String) -> Variant:
	return tag_database.select_rows("categories", "id = " + str(category_id), [column])[0][column]


# --- Tags ---

func create_tag(tag_name: String, tag_category: int, tag_desc: String, tag_group: int, tooltip: String = "", priority: int = 0) -> void:
	var clean_tag: String = tag_name.strip_edges().to_lower()
	if not has_tag(clean_tag):
		var new_tag: Dictionary = {
			"name": clean_tag,
			"is_valid": 1}
	
		tag_database.insert_row("tags", new_tag)
		
		register_tag_to_memory(tag_database.last_insert_rowid, clean_tag, true)
		log_message("Tag created: " + "\"" + clean_tag + "\"", LogLevel.INFO)
	
	var tag_id: int = get_tag_id(clean_tag)
	
	@warning_ignore("incompatible_ternary")
	var new_data: Dictionary = {
		"tag_id": tag_id,
		"category_id": tag_category,
		"description": tag_desc if not tag_desc.is_empty() else null,
		"priority": priority,
		"group_id": tag_group if 0 < tag_group else null,
		"tooltip": tooltip if not tooltip.is_empty() else null}
	
	if tag_database.insert_row("data", new_data):
		tags_with_data[clean_tag] = true
		tag_created.emit(clean_tag, tag_id)


func set_data_columns(columns: Dictionary) -> bool:
	if columns.is_empty():
		return true
	
	tag_database.query("BEGIN TRANSACTION;")
	for tag: Variant in columns:
		var row: Dictionary = columns[tag]
		if not row.has("tag_id"):
			continue
		var keys: Array = row.keys()
		var placeholders: Array[String] = []
		placeholders.resize(keys.size())
		placeholders.fill("?")
		var sql: String = "INSERT OR REPLACE INTO data (%s) VALUES (%s);" % [", ".join(keys), ", ".join(placeholders)]
		var bindings: Array = []
		for k: Variant in keys:
			bindings.append(row[k])
		if not tag_database.query_with_bindings(sql, bindings):
			tag_database.query("ROLLBACK;")
			return false
	tag_database.query("COMMIT;")
	
	for tag: Variant in columns.keys():
		if not columns[tag].has("tag_id"):
			continue
		var clean_tag: String = str(tag).strip_edges().to_lower()
		tags_with_data[clean_tag] = true
	
	return true


func create_empty_tag(tag_name: String) -> void:
	var clean_tag: String = tag_name.strip_edges().to_lower()
	if clean_tag.is_empty() or has_tag(clean_tag):
		return
	
	var new_tag: Dictionary = {
		"name": clean_tag,
		"is_valid": 1}
	
	tag_database.insert_row("tags", new_tag)
	var new_id: int = tag_database.last_insert_rowid
	register_tag_to_memory(new_id, clean_tag, true)
	
	tag_created.emit(clean_tag, new_id)
	log_message("Tag created: \"" + clean_tag + "\"", LogLevel.INFO)


func create_empty_tags(tags: Array[String], create_valid: bool = true) -> void:
	var new_rows: Array[Dictionary] = []
	var seen: Dictionary = {}
	
	for tag: String in tags:
		var clean_tag: String = tag.strip_edges().to_lower()
		if clean_tag.is_empty() or seen.has(clean_tag) or has_tag(clean_tag):
			continue
		seen[clean_tag] = true
		new_rows.append({"name": clean_tag, "is_valid": int(create_valid)})
	
	if new_rows.is_empty():
		return
	
	tag_database.insert_rows("tags", new_rows)
	
	tag_database.query_with_bindings(
			"SELECT id, name FROM tags ORDER BY id DESC LIMIT ?;",
			[new_rows.size()])
	
	for new_tag: Dictionary in tag_database.query_result:
		register_tag_to_memory(new_tag["id"], new_tag["name"], create_valid)
	
	tags_created.emit(tags.duplicate())
	log_message("Tags created: " + ", ".join(tags), LogLevel.INFO)


func get_tag_data_column(tag_id: int, column: String) -> Variant:
	var select_result: Array = tag_database.select_rows(
			"data",
			"tag_id = " + str(tag_id),
			[column])
	if select_result.is_empty():
		return null
	else:
		var data: Dictionary = select_result[0]
		return data.get(column)


func get_tag_data_columns(tag_id: int, columns:Array[String]) -> Dictionary[String, Variant]:
	var return_columns: Dictionary[String, Variant] = {}
	var data: Array = tag_database.select_rows("data", "tag_id = " + str(tag_id), columns)
	
	if not data.is_empty():
		for column in data[0]:
			return_columns[column] = data[0][column]
	
	return return_columns


func get_tag_data(tag_id: int) -> Dictionary[String, Variant]:
	tag_database.query_with_bindings(
			"""
			SELECT tags.name, tags.is_valid,
				data.priority, data.category_id, data.description, data.tooltip, data.group_id
			FROM tags
			LEFT JOIN data ON data.tag_id = tags.id
			WHERE tags.id = ?
			LIMIT 1;
			""", [tag_id])
	
	if tag_database.query_result.is_empty():
		return {}
	
	var result: Dictionary = tag_database.query_result[0].duplicate()
	
	var priority_val: Variant = result.get("priority")
	var category_val: Variant = result.get("category_id")
	var desc: Variant = result.get("description")
	var tooltip: Variant = result.get("tooltip")
	var group: Variant = result.get("group_id")

	var tag_data: Dictionary[String, Variant] = {
		"tag": result.get("name", ""),
		"aliases": get_aliases_to(tag_id),
		"suggestions": get_suggestions(tag_id),
		"parents": get_parents(tag_id),
		"is_valid": bool(result.get("is_valid", true)),
		"priority": int(priority_val) if priority_val != null else 0,
		"category": int(category_val) if category_val != null else 1,
		"description": str(desc) if desc != null else "",
		"tooltip": str(tooltip) if tooltip != null else "",
		"group": int(group) if group != null else 0,
		"suggested_groups": get_suggested_groups(tag_id)}
	
	return tag_data


# Will only get tag data in the tag & data tables.
func get_tags_data(tags:Array[int]) -> Dictionary:
	var id_query: String = "(" + ", ".join(tags) + ")"
	var tags_data: Dictionary = {}
	
	tag_database.query(
			"SELECT tags.id, tags.name, tags.is_valid, 
			data.priority, data.category_id, data.description, data.tooltip, data.group_id 
			FROM tags 
			LEFT JOIN data ON data.tag_id = tags.id 
			WHERE tags.id IN " + id_query + ";")
	
	for tag in tag_database.query_result:
		tags_data[tag["id"]] = {
			"tag": tag["name"],
			"is_valid":bool(tag["is_valid"]),
			"priority": tag["priority"],
			"category": tag["category_id"],
			"description": tag["description"] if tag["description"] != null else "",
			"tooltip": tag["tooltip"] if tag["tooltip"] != null else "",
			"group": tag["group_id"] if tag["group_id"] != null else 0}
	
	return tags_data


func delete_tag_data(tag_id: int) -> void:
	tag_database.delete_rows(
			"data",
			"tag_id = " + str(tag_id))
	tag_database.delete_rows(
		"relationships",
		"child = " + str(tag_id))
	
	tag_validity_registry.erase(tag_id)
	tag_deleted.emit(tag_id)


func get_all_ids() -> Array[int]:
	var all_ids: Array[int] = []
	var result: Array = tag_database.select_rows(
			"tags",
			"",
			["id"])
	for row in result:
		all_ids.append(row["id"])
	return all_ids


# --- Parents ---

func add_parents(to: int, new_parent_tags: Array) -> void:
	# add is an array full of STRINGS, not integers!
	var add: Array[String] = Array(new_parent_tags, TYPE_STRING, &"", null) # For now
	var new_rows: Array[Dictionary] = [] # Storing the new cells to insert in 1 call
	var existing_parents := tag_database.select_rows(
			"relationships",
			"child = " + str(to),
			["parent"])
	
	var existing_ids: Array[int] = []
	
	for parent in existing_parents:
		existing_ids.append(parent["parent"])
	
	existing_ids.sort()
	
	var new_empty_parents: Array[String] = []
	for parent in add: # Creating all parents in 1 call
		if not has_tag(parent):
			new_empty_parents.append(parent)
	if not new_empty_parents.is_empty():
		create_empty_tags(new_empty_parents)
	var all_tag_ids: Dictionary = get_tags_ids(add)
	
	for parent_string in all_tag_ids: # Assigning parents.
		if Arrays.binary_search(existing_ids, all_tag_ids[parent_string]) == -1:
			new_rows.append({"parent": all_tag_ids[parent_string], "child": to})
	
	tag_database.insert_rows("relationships", new_rows)


func remove_parents(from: int, remove: Array[int]) -> void:
	# parents is an array full of STRINGS, not integers!
	var remove_these: String = "(" + ", ".join(remove) + ")"
	
	tag_database.query("DELETE FROM relationships WHERE child = " + str(from) + " AND parent IN " + remove_these + ";")


func remove_all_parents_from(from: int) -> void:
	tag_database.delete_rows("relationships", "child = " + str(from))


func get_parents(from: int) -> Array[int]:
	var parents: Array[int] = []
	
	for parent in tag_database.select_rows("relationships", "child = " + str(from), ["parent"]):
		parents.append(parent["parent"])
	
	return parents


# Returns the parents from tag_id and the parents from those parents and so on.
func get_parents_recursive(tag_id: int, _queued_parents: Array[int] = [], _iteration: int = 0) -> Array[int]:
	# We get all parents from tag_id
	var all_parents: Array[int] = get_parents(tag_id)
	
	if _iteration == 0:
		# If it's the first call, then also add tag_id to not include it in future searches.
		_queued_parents.append(tag_id)
	elif MAX_PARENT_RECURSION <= _iteration:
		# If we're too deep in recursion, break the loop. Save your base!!!
		# Also it means I did something wrong on the next part of the code.
		return all_parents
	
	# We remove the queued ones from the ones we still need to search:
	# all_parents - queued_parents
	# [0, 1, 2] - [0, 2] = [1]
	Arrays.subtract_array(all_parents, _queued_parents, true)
	# We add all_parents to the queue since they are uniques.
	_queued_parents.append_array(all_parents)
	
	for parent_tag in all_parents: # Now we're only looking for non-queued ones.
		for parent in get_parents(parent_tag):
			# Get them, but also show which ones are already on queue.
			var subparents := get_parents_recursive(parent, _queued_parents, _iteration + 1)
			Arrays.append_uniques(all_parents, subparents) # And only append non-repeats
	
	return all_parents

# --- Suggestions ---

func add_suggestions(to: int, add: Array[String]) -> void:
	var new_rows: Array[Dictionary] = []
	var existing: Array[int] = []
	
	for suggestion in tag_database.select_rows("suggestions", "tag_id = " + str(to), ["suggestion_id"]):
		existing.append(suggestion["suggestion_id"])
	
	existing.sort()
	
	var new_empty: Array[String] = []
	
	for suggestion in add:
		if not has_tag(suggestion):
			new_empty.append(suggestion)
	
	if not new_empty.is_empty():
		create_empty_tags(new_empty)
	
	var ids: Array[int] = Array(get_tags_ids(add).values(), TYPE_INT, &"", null)
	
	for add_id in ids:
		if Arrays.binary_search(existing, add_id) == -1:
			new_rows.append({"tag_id": to, "suggestion_id": add_id})
	
	tag_database.insert_rows("suggestions", new_rows)


func remove_suggestions(from: int, remove: Array[int]) -> void:
	var remove_these: String = "(" + ", ".join(remove) + ")"
	
	tag_database.query("DELETE FROM suggestions WHERE tag_id = " + str(from) + " AND suggestion_id IN " + remove_these + ";")


func remove_all_suggestions(from: int) -> void:
	tag_database.delete_rows("suggestions", "tag_id = " + str(from))


func get_suggestions(for_tag: int) -> Array[int]:
	var suggestions: Array[int] = []
	
	for suggestion in tag_database.select_rows("suggestions", "tag_id = " + str(for_tag), ["suggestion_id"]):
		suggestions.append(suggestion["suggestion_id"])
	
	return suggestions


# Iterates through the tags(ints) and returns a suggestion list
func get_suggestions_for_tags(tags: Array) -> Array[int]:
	var valid_ids: Array[int] = []
	if tags.is_empty():
		return valid_ids
	
	var suggestion_ids: Array[int] = []
	valid_ids.assign(
			tags.filter(
					func(i) -> bool:
						return typeof(i) == TYPE_INT))
	if valid_ids.is_empty():
		return suggestion_ids
	var query: String = "SELECT suggestion_id FROM suggestions WHERE tag_id IN (" + ", ".join(valid_ids) + ");"
	var result: bool = tag_database.query(query)
	if not result:
		return suggestion_ids
	for res in tag_database.query_result:
		suggestion_ids.append(res["suggestion_id"])
	
	return suggestion_ids


# --- Group Collections ---

func get_suggested_groups(from_tag: int) -> Array[int]:
	var suggested_groups: Array[int] = []
	for group in tag_database.select_rows("group_suggestions", "tag_id = " + str(from_tag), ["group_id"]):
		suggested_groups.append(group["group_id"])
	return suggested_groups
# --- Hydrus Categories ---

func set_hydrus_category_prefix(category_id: int, prefix: String) -> void:
	tag_database.update_rows("categories", "id = " + str(category_id), {"hydrus_prefix": prefix})


func remove_hydrus_category_prefix(category_id: int) -> void:
	tag_database.delete_rows("hydrus_prefixes", "category_id = " + str(category_id))


func get_hydrus_category_prefix(category_id: int) -> String:
	var data := tag_database.select_rows("categories", "id = " + str(category_id), ["hydrus_prefix"])
	if data.is_empty() or data[0]["hydrus_prefix"] == null:
		return ""
	return data[0]["hydrus_prefix"]

# --- Sites ---

func create_site(site_name: String, tag_whitespace: String, tag_separator: String, use_prefix: bool) -> int:
	@warning_ignore("incompatible_ternary")
	tag_database.insert_row(
			"sites",
			{
				"name": site_name if not site_name.is_empty() else null,
				"whitespace": tag_whitespace,
				"separator": tag_separator,
				"use_prefix": int(use_prefix)
			})
	website_created.emit(tag_database.last_insert_rowid, site_name)
	return tag_database.last_insert_rowid


func update_site(site: int, rows: Dictionary) -> void:
	if rows.is_empty():
		return
	
	tag_database.update_rows(
			"sites",
			"id = " + str(site),
			rows)
	
	website_updated.emit(site, rows.duplicate(true))


func delete_site(site_id: int) -> void:
	tag_database.delete_rows("sites", "id = " + str(site_id))
	website_deleted.emit(site_id)


func get_site_data(site_id: int) -> Dictionary:
	var site := tag_database.select_rows("sites", "id = " + str(site_id), ["*"])
	return {
		"name": site[0]["name"] if site[0]["name"] != null else "",
		"whitespace": site[0]["whitespace"],
		"separator": site[0]["separator"],
		"use_prefix": bool(site[0]["use_prefix"])}


func get_site_formatting(site_id: int) -> Dictionary:
	var site := tag_database.select_rows("sites", "id = " + str(site_id), ["whitespace", "separator", "use_prefix"])
	return {
		"whitespace": site[0]["whitespace"],
		"separator": site[0]["separator"],
		"use_prefix": bool(site[0]["use_prefix"])}


func site_uses_prefixes(site_id: int) -> bool:
	var site: Array = tag_database.select_rows("sites", "id = " + str(site_id), ["use_prefix"])
	if site.is_empty():
		return false
	var prefix_bit: int = site[0].get("use_prefix", 0)
	return bool(prefix_bit)


func get_sites() -> Dictionary:
	var all_sites: Dictionary = {}
	var result: Array = tag_database.select_rows("sites", "", ["*"])
	for site in result:
		all_sites[site["id"]] = {
			"name": site["name"] if site["name"] != null else "",
			"whitespace": site["whitespace"],
			"separator": site["separator"]}
	return all_sites


func get_site_count() -> int:
	tag_database.query("SELECT COUNT(id) FROM sites;")
	return tag_database.query_result[0]["COUNT(id)"]


# ---- Table Updaters ----

func update_category(category_id: int, category_data: Dictionary) -> void:
	tag_database.update_rows(
			"categories",
			"id = " + str(category_id),
			category_data)


func update_group(group_id: int, group_data: Dictionary) -> void:
	tag_database.update_rows(
			"groups",
			"id = " + str(group_id),
			group_data)


# This one updates only the entry. Only editable data is the name and if it's valid.
func update_tag(tag_id: int, update_data: Dictionary) -> void:
	tag_database.update_rows("tags", "id = " + str(tag_id), update_data)


# This one contains further data linked to the tag. Wiki, desc, tooltip, etc.
func update_tag_data(tag_id: int, update_data: Dictionary) -> void:
	tag_database.query_with_bindings("SELECT 1 FROM data WHERE tag_id = ? LIMIT 1;", [tag_id])
	if tag_database.query_result.is_empty():
		var insert_data: Dictionary = update_data.duplicate()
		insert_data["tag_id"] = tag_id
		tag_database.insert_row("data", insert_data)
	else:
		tag_database.update_rows("data", "tag_id = " + str(tag_id), update_data)
	
	tag_database.query_with_bindings("SELECT name FROM tags WHERE id = ? LIMIT 1;", [tag_id])
	if not tag_database.query_result.is_empty():
		var clean_name: String = str(tag_database.query_result[0]["name"]).strip_edges().to_lower()
		loaded_tags[clean_name] = tag_id
		tags_with_data[clean_name] = true
	
	tag_updated.emit(tag_id)


# --- Utility ---

func get_all_tag_ids(with_data: bool) -> Array[int]:
	if with_data:
		var all_tags: Array[int] = []
		for result in tag_database.select_rows("data", "", ["tag_id"]):
			all_tags.append(result["tag_id"])
		return all_tags
	else:
		return Array(loaded_tags.values(), TYPE_INT, &"", null)


func get_all_tag_names(with_data: bool) -> Array[String]:
	var all_tags: Array[String] = []
	if with_data:
		tag_database.query("SELECT tags.name FROM data LEFT JOIN tags ON data.tag_id = tags.id")
		for result in tag_database.query_result:
			all_tags.append(result["name"])
		return all_tags
	else:
		var result: Array = tag_database.select_rows(
				"tags",
				"",
				["id", "name"])
		for result_dict in result:
			loaded_tags[result_dict["name"]] = result_dict["id"]
		return Array(loaded_tags.keys(), TYPE_STRING, &"", null)


func get_tag_id(tag_name: String) -> int:
	var clean_name: String = tag_name.strip_edges().to_lower()
	if loaded_tags.has(clean_name):
		return loaded_tags[clean_name]
	
	var query: String = """
		SELECT t.id
		FROM tags AS t
		LEFT JOIN data AS d ON d.tag_id = t.id
		WHERE t.name = ? COLLATE NOCASE
		ORDER BY (d.id IS NOT NULL) DESC, t.id ASC
		LIMIT 1;
	"""
	tag_database.query_with_bindings(query, [clean_name])
	
	var result: Array = tag_database.query_result
	if result.is_empty():
		return -1

	var tag_id: int = result[0]["id"]
	loaded_tags[clean_name] = tag_id
	return tag_id


func get_tags_ids(tag_array: Array[String]) -> Dictionary[String, int]:
	var return_dict: Dictionary[String, int] = {}
	if tag_array.is_empty():
		return return_dict
	
	var uncached: Array[String] = []
	var seen_uncached: Dictionary = {}
	
	for tag: String in tag_array:
		var clean_tag: String = tag.strip_edges().to_lower()
		if loaded_tags.has(clean_tag):
			return_dict[tag] = loaded_tags[clean_tag]
		elif not clean_tag.is_empty() and not seen_uncached.has(clean_tag):
			seen_uncached[clean_tag] = true
			uncached.append(clean_tag)
	
	if not uncached.is_empty():
		var placeholders: Array[String] = []
		placeholders.resize(uncached.size())
		placeholders.fill("?")
		var query: String = "SELECT id, name, is_valid FROM tags WHERE name IN (%s);" % ", ".join(placeholders)
		tag_database.query_with_bindings(query, uncached)
	
		for row: Dictionary in tag_database.query_result:
			var row_id: int = row["id"]
			var row_name: String = str(row["name"]).strip_edges().to_lower()
			loaded_tags[row_name] = row_id
			tag_validity_registry[row_id] = bool(row["is_valid"])
	
		for tag: String in tag_array:
			var clean_tag: String = tag.strip_edges().to_lower()
			if loaded_tags.has(clean_tag):
				return_dict[tag] = loaded_tags[clean_tag]
	
	return return_dict


# Use when you need to get the name of 1 tag. If you need a huge number
# better use "get_tags_name"
func get_tag_name(tag_id: int) -> String:
	return tag_database.select_rows("tags", "id = " + str(tag_id), ["name"])[0]["name"]


# preserve_order makes sure that the result names match the order of the given id_list.
func get_tags_name(id_list: Array[int], use_prefixes: bool = false) -> Dictionary[int, String]:
	var tag_names: Dictionary[int, String] = {}
	if id_list.is_empty():
		return tag_names
	
	var string_ids: String = "(" + ", ".join(id_list) + ")"
	var query: String = ""
	if use_prefixes:
		query = "SELECT t.id, t.name, d.category_id FROM tags AS t LEFT JOIN data AS d ON t.id = d.tag_id WHERE t.id IN %s;" % string_ids
	else:
		query = "SELECT id, name FROM tags WHERE id IN %s;" % string_ids
	
	var prefixes: Dictionary[int, String] = {}
	if use_prefixes:
		for category in tag_database.select_rows("categories", "", ["id", "hydrus_prefix"]):
			var prefix_data: Variant = category.get("hydrus_prefix")
			if typeof(prefix_data) == TYPE_STRING:
				prefixes[category["id"]] = prefix_data + ":"
			else:
				prefixes[category["id"]] = ""
	
	tag_database.query(query)
	for result in tag_database.query_result:
		var text: String = result["name"]
		if use_prefixes:
			var category_id_data: Variant = result.get("category_id")
			var type: int = typeof(category_id_data)
			if type == TYPE_INT or type == TYPE_FLOAT:
				var category: int = int(category_id_data)
				var category_data: Variant = prefixes.get(category, "")
				if typeof(category_data) == TYPE_STRING:
					var prefix: String = category_data
					if not prefix.is_empty():
						text = prefix + text
		tag_names[result["id"]] = text
	
	return tag_names


func get_tags(id_list: Array[int]) -> Dictionary:
	var tags_dict: Dictionary = {}
	var string_ids: String = "(" + ", ".join(id_list) + ")"
	tag_database.query("SELECT * FROM tags WHERE id IN " + string_ids + ";")
	for tag in tag_database.query_result:
		tags_dict[tag["id"]] = {"name": tag["name"], "is_valid": tag["is_valid"]}
	return tags_dict


func has_data(tag_id: int) -> bool:
	var result: Array = tag_database.select_rows(
			"data",
			"tag_id = " + str(tag_id),
			["id"])
	return not result.is_empty()


func has_tag_data(tag: String) -> bool:
	var clean_tag: String = tag.strip_edges().to_lower()
	
	if tags_with_data.has(clean_tag):
		return tags_with_data[clean_tag]
	
	var query: String = """
		SELECT 1
		FROM tags AS t
		WHERE t.name = ?
			AND EXISTS (
				SELECT 1
				FROM data AS d
				WHERE d.tag_id = t.id
			)
		LIMIT 1;
	"""
	tag_database.query_with_bindings(query, [clean_tag])
	var result: Array = tag_database.query_result
	
	if result.is_empty():
		tags_with_data[clean_tag] = false
		return false
	else:
		tags_with_data[clean_tag] = true
		return true


func has_tag(tag_name: String) -> bool:
	var clean_tag: String = tag_name.strip_edges().to_lower()
	if clean_tag.is_empty():
		return false
	if loaded_tags.has(clean_tag):
		return true
	
	tag_database.query_with_bindings(
			"SELECT id, is_valid FROM tags WHERE name = ? LIMIT 1;",
			[clean_tag])
	var columns: Array = tag_database.query_result
	if columns.is_empty():
		return false
	
	var column: Dictionary = columns[0]
	var tag_id: int = column["id"]
	loaded_tags[clean_tag] = tag_id
	tag_validity_registry[tag_id] = bool(column["is_valid"])
	
	return true


func has_tags(tag_array: Array[String]) -> Dictionary[String, bool]:
	var return_dict: Dictionary[String, bool] = {}
	if tag_array.is_empty():
		return return_dict
	
	var uncached: Array[String] = []
	var seen_uncached: Dictionary = {}
	
	for tag: String in tag_array:
		var clean_tag: String = tag.strip_edges().to_lower()
		if clean_tag.is_empty():
			return_dict[tag] = false
		elif loaded_tags.has(clean_tag):
			return_dict[tag] = true
		else:
			return_dict[tag] = false
			if not seen_uncached.has(clean_tag):
				seen_uncached[clean_tag] = true
				uncached.append(clean_tag)
	
	if not uncached.is_empty():
		const CHUNK_SIZE: int = 500
		for offset: int in range(0, uncached.size(), CHUNK_SIZE):
			var chunk: Array[String] = uncached.slice(offset, offset + CHUNK_SIZE)
			var placeholders: Array[String] = []
			placeholders.resize(chunk.size())
			placeholders.fill("?")
			var query: String = "SELECT id, name, is_valid FROM tags WHERE name IN (%s);" % ", ".join(placeholders)
			tag_database.query_with_bindings(query, chunk)
			
			for row: Dictionary in tag_database.query_result:
				var row_id: int = row["id"]
				var row_name: String = str(row["name"]).strip_edges().to_lower()
				loaded_tags[row_name] = row_id
				tag_validity_registry[row_id] = bool(row["is_valid"])
		
		for tag: String in tag_array:
			var clean_tag: String = tag.strip_edges().to_lower()
			if loaded_tags.has(clean_tag):
				return_dict[tag] = true
	
	return return_dict


func has_tag_id(tag_id: int) -> bool:
	return not tag_database.select_rows(
		"tag",
		"id = " + str(tag_id),
		["id"]).is_empty()


func is_tag_valid(id: int) -> bool:
	if tag_validity_registry.has(id):
		return tag_validity_registry[id]
	
	var columns: Array = tag_database.select_rows(
			"tags",
			"id = %d" % id,
			["is_valid"])
	if columns.is_empty():
		return true
	
	var column: Dictionary = columns[0]
	var column_int: int = column.get("is_valid", 1)
	var valid: bool = bool(column_int)
	tag_validity_registry[id] = valid
	
	return valid


# For single updates
func set_tag_valid(tag_id: int, is_valid: bool) -> void:
	var valid: bool = is_tag_valid(tag_id)
	
	if valid == is_valid: # Only update if needed.
		return
	
	update_tag(tag_id, {"is_valid": int(is_valid)})
	
	tag_validity_registry[tag_id] = is_valid
	
	tags_validity_updated.emit(Array([tag_id], TYPE_INT, &"", null), is_valid)


# For mass updating.
func set_tags_valid(tag_ids: Array[int], is_valid: bool) -> void:
	var ids_string: String = "(" + ", ".join(tag_ids) + ")"
	tag_database.query(
		"UPDATE tags 
		SET is_valid = " + str(int(is_valid)) +\
		" WHERE id IN " + ids_string + ";")
	
	for tag in tag_ids:
		tag_validity_registry[tag] = is_valid
	
	tags_validity_updated.emit(tag_ids.duplicate(), is_valid)


func resize_image(image: Image) -> void:
	if image == null:
		return
	
	var image_res: Vector2i = image.get_size()
	
	if IMAGE_LIMITS.x < image_res.x or IMAGE_LIMITS.y < image_res.y:
		if image_res.x < image_res.y: # Taller
			var new_width: float = (IMAGE_LIMITS.y * 1.0 / float(image_res.y)) * image_res.x
			image.resize(roundi(new_width), IMAGE_LIMITS.y, Image.INTERPOLATE_LANCZOS)
		else:
			var new_height: float = (IMAGE_LIMITS.x * 1.0 / float(image_res.x)) * image_res.y
			image.resize(IMAGE_LIMITS.x, roundi(new_height), Image.INTERPOLATE_LANCZOS)


# --- Prefixes ---
func get_prefixes_data() -> Array[Dictionary]:
	return tag_database.select_rows("prefixes", "", ["*"])


func get_prefixes() -> PackedStringArray:
	var all_prefixes := PackedStringArray()
	for preffix_row in tag_database.select_rows("prefixes", "", ["prefix"]):
		all_prefixes.append(preffix_row["prefix"])
	return all_prefixes


func has_prefix(prefix: String) -> bool:
	return not tag_database.select_rows("prefixes", str("prefix = '", prefix, "'"), ["prefix"]).is_empty()


func get_prefix_formatting(prefix: String) -> String:
	var result: Array = tag_database.select_rows("prefixes", str("prefix = '", prefix, "'"), ["format"])
	return result[0]["format"] if result[0]["format"] != null else ""


func add_prefix(prefix: String, formatting: String) -> void:
	@warning_ignore("incompatible_ternary")
	tag_database.insert_row(
			"prefixes",
			{
				"prefix": prefix,
				"format": formatting if not formatting.is_empty() else null
			})


func erase_prefix(prefix: String) -> void:
	tag_database.delete_rows("prefixes", str("prefix = '", prefix, "'"))


func update_prefix(prefix: String, formatting: String) -> void:
	@warning_ignore("incompatible_ternary")
	tag_database.update_rows(
			"prefixes",
			str("prefix = '", prefix, "'"),
			{"format": formatting if not formatting.is_empty() else null})


func format_prefix(clean_text: String, _prefixes: Array[String] = [], _formats: Array[String] = [], _search: bool = true, _starting_prefix: String = "") -> Array[String]:
	if _starting_prefix == clean_text:
		return [clean_text]
	
	if _search:
		var prefix_dict: Dictionary = {}
		var prefixes: Array[String] = []
		for prefix_tree in get_prefixes_data():
			prefix_dict[prefix_tree["prefix"]] = prefix_tree["format"] if prefix_tree["format"] != null else ""
			prefixes.append(prefix_tree["prefix"])
		prefixes.sort_custom(func(a: String, b: String): return a.length() > b.length())
		for prefix in prefixes:
			_formats.append(prefix_dict[prefix])
		_prefixes = prefixes
	var final_array: Array[String] = []
	
	for part in Strings.split_and_strip(clean_text, PREFIX_SEPARATOR):
		var prefixed: bool = false
		var prefix_idx: int = -1
		for prefix in _prefixes:
			prefix_idx += 1
			if Strings.begins_with_nocasecmp(part, prefix):
				var trimmed_string: String = part.trim_prefix(prefix)
				var args: Array[String] = Strings.split_and_strip(trimmed_string, ",")
				var format: String = _formats[prefix_idx].format(args)
				Arrays.append_uniques(
						final_array,
						format_prefix(
								format,
								_prefixes,
								_formats,
								false,
								clean_text if _search else _starting_prefix))
				prefixed = true
				break
		if not prefixed:
			Arrays.append_uniques(final_array, [part])
	
	return final_array

# --------------


func get_final_tag_ids(current_list: Array[int]) -> Array[int]:
	var all_tags: Dictionary[int, bool] = {}
	var queue: Array[int] = []
	var final_tags: Array[int] = []
	
	queue.assign(current_list)
	
	while not queue.is_empty():
		var aliases: Dictionary[int, int] = get_alias_consequents(queue)
		var next_queue: Array[int] = []
		
		for tag_id: int in queue:
			var resolved_id: int = aliases.get(tag_id, tag_id)
			if all_tags.has(resolved_id):
				continue
			all_tags[resolved_id] = true
			
			var parents: Array[int] = get_parents_recursive(resolved_id)
			for parent_id: int in parents:
				if not all_tags.has(parent_id):
					next_queue.append(parent_id)
		
		queue = next_queue
	
	if all_tags.is_empty():
		return final_tags
	
	var tag_ids: Array[int] = []
	tag_ids.assign(all_tags.keys())
	
	var placeholders: PackedStringArray = []
	placeholders.resize(tag_ids.size())
	placeholders.fill("?")
	
	var query: String = "
		SELECT id, is_valid
		FROM tags
		WHERE id IN (" + ", ".join(placeholders) + ");"
	tag_database.query_with_bindings(query, tag_ids)
	
	for row in tag_database.query_result:
		if not row.get("is_valid", true) and not settings.include_invalid:
			continue
		
		final_tags.append(row["id"])
	
	return final_tags


func sort_tag_ids_by_priority(tag_ids: Array[int]) -> Dictionary:
	var sorted_ids: Dictionary = {}
	
	if tag_ids.is_empty():
		return sorted_ids
	
	var editing := tag_ids.duplicate()
	editing.sort()
	var query_string: String = "(" + ", ".join(tag_ids) + ")"
	tag_database.query(
		"SELECT tag_id, priority FROM data WHERE tag_id IN " + query_string + ";")
	
	for tag in tag_database.query_result:
		if not sorted_ids.has(tag["priority"]):
			sorted_ids[tag["priority"]] = Array([], TYPE_INT, &"", null)
		sorted_ids[tag["priority"]].append(tag["tag_id"])
		
		var search_idx: int = Arrays.binary_search(editing, tag["tag_id"])
		if 0 <= search_idx:
			editing.remove_at(search_idx)
	
	if not editing.is_empty():
		if not sorted_ids.has(0):
			sorted_ids[0] = Array([], TYPE_INT, &"", null)
		sorted_ids[0].append_array(editing)
	
	return sorted_ids


func register_tag_to_memory(tag_id: int, tag_name: String, is_valid: bool) -> void:
	loaded_tags[tag_name] = tag_id
	tag_validity_registry[tag_id] = is_valid


#region Convenience Methods
# These methods just simplify things, even if they are repeating code.
# Lazyness for the win.
# ---------- Updaters ----------

func set_tag_desc(tag_id: int, desc: String) -> void:
	update_tag_data(tag_id, {"description": desc})


func set_tag_category(tag_id: int, category_id: int) -> void:
	update_tag_data(tag_id, {"category": category_id})


func set_tag_priority(tag_id: int, priority: int) -> void:
	update_tag_data(tag_id, {"priority": priority})


func set_tag_tooltip(tag_id: int, tooltip: String) -> void:
	update_tag_data(tag_id, {"tooltip": tooltip})


func set_tag_group(tag_id: int, group_id: int) -> void:
	update_tag_data(tag_id, {"tag_group": group_id})


# Do what needs before quitting. Then quit
func quit_request() -> void:
	SingletonManager.eSixAPI.close_esix_api()
	tag_database.close_db()
	settings.save()
	if not is_singleton_ready():
		await singleton_finished
	get_tree().quit()


func _get_effective_threshold(query_length: int) -> float:
	if query_length == 3:
		return 0.66
	return LEV_DISTANCE


func _append_ranked_results(scored: Array[Dictionary], limit: int) -> PackedStringArray:
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if not is_equal_approx(a["score"], b["score"]):
			return a["score"] > b["score"]
		return a["length"] < b["length"]
	)

	var results: PackedStringArray = []
	var count: int = mini(limit, scored.size())
	for i: int in range(count):
		results.append(scored[i]["name"])
	return results


func search_for_tag_prefix(text: String, limit: int = 10, use_distance: bool = false, with_data: bool = false) -> PackedStringArray:
	var clean_text: String = text.strip_edges()
	if clean_text.is_empty() or limit <= 0:
		return []

	var upper_text: String = clean_text.to_upper()
	var prefix_len: int = upper_text.length()
	var scored: Array[Dictionary] = []
	var seen: Dictionary = {}
	
	var p_prefix: String = ""
	if with_data:
		p_prefix = """
			SELECT t.name
			FROM tags AS t
			WHERE t.name LIKE ? ESCAPE '\\'
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY
				CASE
					WHEN t.name = ? COLLATE NOCASE THEN 1
					ELSE 2
				END ASC,
				LENGTH(t.name) ASC
			LIMIT ?;
		"""
	else:
		p_prefix = """
			SELECT name
			FROM tags
			WHERE name LIKE ? ESCAPE '\\'
			ORDER BY
				CASE
					WHEN name = ? COLLATE NOCASE THEN 1
					ELSE 2
				END ASC,
				LENGTH(name) ASC
			LIMIT ?;
		"""

	var exact_fetch_limit: int = maxi(limit * 3, 30)
	tag_database.query_with_bindings(p_prefix, [
		_escape_like_pattern(clean_text) + "%",
		clean_text,
		exact_fetch_limit
	])

	for column: Dictionary in tag_database.query_result:
		var tag: String = column["name"]
		seen[tag] = true
		var tier_score: float = 1.20 if tag.to_upper() == upper_text else 1.10
		scored.append({
			"name": tag,
			"score": tier_score,
			"length": tag.length()
		})

	if not use_distance or scored.size() >= limit or clean_text.length() < 3:
		return _append_ranked_results(scored, limit)

	var threshold: float = _get_effective_threshold(clean_text.length())
	var min_len: int = maxi(1, ceili(float(clean_text.length()) * threshold))
	var p_fuzzy: String = ""
	if with_data:
		p_fuzzy = """
			SELECT t.name
			FROM tags AS t
			WHERE LENGTH(t.name) >= ?
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY LENGTH(t.name) ASC
			LIMIT ?;
		"""
	else:
		p_fuzzy = "SELECT name FROM tags WHERE LENGTH(name) >= ? ORDER BY LENGTH(name) ASC LIMIT ?;"
	tag_database.query_with_bindings(p_fuzzy, [min_len, LEV_LOOP_LIMIT])

	var loop: int = 0
	for column: Dictionary in tag_database.query_result:
		loop += 1
		var tag: String = column["name"]
		if seen.has(tag):
			if LEV_LOOP_LIMIT <= loop:
				break
			continue

		var upper_tag: String = tag.to_upper()
		var tag_prefix: String = upper_tag.substr(0, prefix_len)
		var best_score: float = Strings.levenshtein_similarity(upper_text, tag_prefix, threshold)
	
		var words: PackedStringArray = upper_tag.split(" ", false)
		if words.size() > 1:
			for i: int in range(1, words.size()):
				var word_prefix: String = words[i].substr(0, prefix_len)
				var word_score: float = Strings.levenshtein_similarity(upper_text, word_prefix, threshold) - 0.02
				if word_score > best_score:
					best_score = word_score
	
		if threshold <= best_score:
			seen[tag] = true
			scored.append({
				"name": tag,
				"score": best_score,
				"length": tag.length()
			})
	
		if LEV_LOOP_LIMIT <= loop:
			break
	
	return _append_ranked_results(scored, limit)


func search_for_tag_suffix(text: String, limit: int = 10, use_distance: bool = false, with_data: bool = false) -> PackedStringArray:
	var clean_text: String = text.strip_edges()
	if clean_text.is_empty() or limit <= 0:
		return []
	
	var upper_text: String = clean_text.to_upper()
	var suffix_len: int = upper_text.length()
	var scored: Array[Dictionary] = []
	var seen: Dictionary = {}

	var p_suffix: String = ""
	if with_data:
		p_suffix = """
			SELECT t.name
			FROM tags AS t
			WHERE t.name LIKE ? ESCAPE '\\'
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY
				CASE
					WHEN t.name = ? COLLATE NOCASE THEN 1
					WHEN t.name LIKE ? ESCAPE '\\' THEN 2
					ELSE 3
				END ASC,
				LENGTH(t.name) ASC
			LIMIT ?;
		"""
	else:
		p_suffix = """
			SELECT name
			FROM tags
			WHERE name LIKE ? ESCAPE '\\'
			ORDER BY
				CASE
					WHEN name = ? COLLATE NOCASE THEN 1
					WHEN name LIKE ? ESCAPE '\\' THEN 2
					ELSE 3
				END ASC,
				LENGTH(name) ASC
			LIMIT ?;
		"""

	var exact_fetch_limit: int = maxi(limit * 3, 30)
	tag_database.query_with_bindings(p_suffix, [
		"%" + _escape_like_pattern(clean_text),
		clean_text,
		"% " + _escape_like_pattern(clean_text),
		exact_fetch_limit
	])

	for column: Dictionary in tag_database.query_result:
		var tag: String = column["name"]
		seen[tag] = true
		var upper_tag: String = tag.to_upper()
		var tier_score: float = 0.85
		if upper_tag == upper_text:
			tier_score = 1.20
		elif upper_tag.ends_with(" " + upper_text):
			tier_score = 1.05
		scored.append({
			"name": tag,
			"score": tier_score,
			"length": tag.length()
		})

	if not use_distance or scored.size() >= limit or clean_text.length() < 3:
		return _append_ranked_results(scored, limit)
	
	var threshold: float = _get_effective_threshold(clean_text.length())
	var min_len: int = maxi(1, ceili(float(clean_text.length()) * threshold))
	var p_fuzzy: String = ""
	if with_data:
		p_fuzzy = """
			SELECT t.name
			FROM tags AS t
			WHERE LENGTH(t.name) >= ?
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY LENGTH(t.name) ASC
			LIMIT ?;
		"""
	else:
		p_fuzzy = "SELECT name FROM tags WHERE LENGTH(name) >= ? ORDER BY LENGTH(name) ASC LIMIT ?;"
	tag_database.query_with_bindings(p_fuzzy, [min_len, LEV_LOOP_LIMIT])

	var loop: int = 0
	for column: Dictionary in tag_database.query_result:
		loop += 1
		var tag: String = column["name"]
		if seen.has(tag):
			if LEV_LOOP_LIMIT <= loop:
				break
			continue

		var upper_tag: String = tag.to_upper()
		var tag_suffix: String = upper_tag.substr(maxi(0, upper_tag.length() - suffix_len))
		var best_score: float = Strings.levenshtein_similarity(upper_text, tag_suffix, threshold)
	
		var words: PackedStringArray = upper_tag.split(" ", false)
		if words.size() > 1:
			for i: int in range(words.size() - 1):
				var word: String = words[i]
				var word_suffix: String = word.substr(maxi(0, word.length() - suffix_len))
				var word_score: float = Strings.levenshtein_similarity(upper_text, word_suffix, threshold) - 0.02
				if word_score > best_score:
					best_score = word_score

		if threshold <= best_score:
			seen[tag] = true
			scored.append({
				"name": tag,
				"score": best_score,
				"length": tag.length()
			})

		if LEV_LOOP_LIMIT <= loop:
			break

	return _append_ranked_results(scored, limit)


func search_for_tag_contains(text: String, limit: int = 10, use_distance: bool = false, with_data: bool = false) -> PackedStringArray:
	var clean_text: String = text.strip_edges()
	if clean_text.is_empty() or limit <= 0:
		return []

	var upper_text: String = clean_text.to_upper()
	var scored: Array[Dictionary] = []
	var seen: Dictionary = {}
	
	var p_like: String = ""
	if with_data:
		p_like = """
			SELECT t.name
			FROM tags AS t
			WHERE t.name LIKE ? ESCAPE '\\'
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY
				CASE
					WHEN t.name = ? COLLATE NOCASE THEN 1
					WHEN t.name LIKE ? ESCAPE '\\' THEN 2
					WHEN t.name LIKE ? ESCAPE '\\' THEN 3
					ELSE 4
				END ASC,
				LENGTH(t.name) ASC
			LIMIT ?;
		"""
	else:
		p_like = """
			SELECT name
			FROM tags
			WHERE name LIKE ? ESCAPE '\\'
			ORDER BY
				CASE
					WHEN name = ? COLLATE NOCASE THEN 1
					WHEN name LIKE ? ESCAPE '\\'  THEN 2
					WHEN name LIKE ? ESCAPE '\\' THEN 3
					ELSE 4
				END ASC,
				LENGTH(name) ASC
			LIMIT ?;
		"""

	var exact_fetch_limit: int = maxi(limit * 3, 30)
	tag_database.query_with_bindings(p_like, [
		"%" + _escape_like_pattern(clean_text) + "%",
		clean_text,
		_escape_like_pattern(clean_text) + "%",
		"% " + _escape_like_pattern(clean_text) + "%",
		exact_fetch_limit
	])

	for column: Dictionary in tag_database.query_result:
		var tag: String = column["name"]
		seen[tag] = true
		var upper_tag: String = tag.to_upper()
		var tier_score: float = 0.85
		if upper_tag == upper_text:
			tier_score = 1.20
		elif upper_tag.begins_with(upper_text):
			tier_score = 1.10
		elif upper_tag.contains(" " + upper_text):
			tier_score = 1.05
		scored.append({
			"name": tag,
			"score": tier_score,
			"length": tag.length()
		})

	if not use_distance or scored.size() >= limit or clean_text.length() < 3:
		return _append_ranked_results(scored, limit)
	
	var threshold: float = _get_effective_threshold(clean_text.length())
	var min_len: int = maxi(1, ceili(float(clean_text.length()) * threshold))
	var p_fuzzy: String = ""
	if with_data:
		p_fuzzy = """
			SELECT t.name
			FROM tags AS t
			WHERE LENGTH(t.name) >= ?
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY LENGTH(t.name) ASC
			LIMIT ?;
		"""
	else:
		p_fuzzy = "SELECT name FROM tags WHERE LENGTH(name) >= ? ORDER BY LENGTH(name) ASC LIMIT ?;"
	tag_database.query_with_bindings(p_fuzzy, [min_len, LEV_LOOP_LIMIT])

	var loop: int = 0
	for column: Dictionary in tag_database.query_result:
		loop += 1
		var tag: String = column["name"]
		if seen.has(tag):
			if LEV_LOOP_LIMIT <= loop:
				break
			continue

		var upper_tag: String = tag.to_upper()
		
		var best_score: float = Strings.levenshtein_similarity(upper_text, upper_tag, threshold)

		# Compare against each individual word in multi-word tags
		var words: PackedStringArray = upper_tag.split(" ", false)
		if words.size() > 1:
			for word: String in words:
				var word_score: float = Strings.levenshtein_similarity(upper_text, word, threshold)
				if word_score > best_score:
					best_score = word_score
		
		if threshold <= best_score:
			seen[tag] = true
			scored.append({
				"name": tag,
				"score": best_score,
				"length": tag.length()
			})

		if LEV_LOOP_LIMIT <= loop:
			break

	return _append_ranked_results(scored, limit)


func search_tag_ids(clean_search: String, mode: int, with_data: bool = true) -> Array[int]:
	var ids: Array[int] = []
	
	if mode == SearchMode.WILDCARD:
		var p_all: String = ""
		if with_data:
			p_all = """
				SELECT t.id
				FROM tags AS t
				WHERE EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
				ORDER BY t.name ASC;
			"""
		else:
			p_all = "SELECT id FROM tags ORDER BY name ASC;"
		tag_database.query(p_all)
		for row: Dictionary in tag_database.query_result:
			ids.append(row["id"])
		return ids
	
	if clean_search.is_empty():
		return ids
	
	if mode == SearchMode.EXACT:
		var p_exact: String = ""
		if with_data:
			p_exact = """
				SELECT t.id
				FROM tags AS t
				WHERE t.name = ?
					AND EXISTS (
						SELECT 1
						FROM data AS d
						WHERE d.tag_id = t.id
					)
				LIMIT 1;
			"""
		else:
			p_exact = "SELECT id FROM tags WHERE name = ? LIMIT 1;"
		tag_database.query_with_bindings(p_exact, [clean_search])
		for row: Dictionary in tag_database.query_result:
			ids.append(row["id"])
		return ids
	
	var escaped_search: String = _escape_like_pattern(clean_search)
	var like_pattern: String = ""
	match mode:
		SearchMode.ENDS_WITH:
			like_pattern = "%" + escaped_search
		SearchMode.BEGINS_WITH:
			like_pattern = escaped_search + "%"
		SearchMode.CONTAINS:
			like_pattern = "%" + escaped_search + "%"
	
	var p_like: String = ""
	if with_data:
		p_like = """
			SELECT t.id
			FROM tags AS t
			WHERE t.name LIKE ? ESCAPE '\\'
				AND EXISTS (
					SELECT 1
					FROM data AS d
					WHERE d.tag_id = t.id
				)
			ORDER BY
				CASE
					WHEN t.name = ? THEN 1
					WHEN t.name LIKE ? ESCAPE '\\' THEN 2
					WHEN t.name LIKE ? ESCAPE '\\' THEN 3
					ELSE 4
				END ASC,
				LENGTH(t.name) ASC;
		"""
	else:
		p_like = """
			SELECT id
			FROM tags
			WHERE name LIKE ? ESCAPE '\\'
			ORDER BY
				CASE
					WHEN name = ? THEN 1
					WHEN name LIKE ? ESCAPE '\\' THEN 2
					WHEN name LIKE ? ESCAPE '\\' THEN 3
					ELSE 4
				END ASC,
				LENGTH(name) ASC;
		"""
	
	tag_database.query_with_bindings(p_like, [
		like_pattern,
		clean_search,
		_escape_like_pattern(clean_search) + "%",
		"% " + _escape_like_pattern(clean_search) + "%"])
	
	for row: Dictionary in tag_database.query_result:
		ids.append(row["id"])
	
	return ids


func save_icon(icon_name: String, icon_image: Image) -> int:
	if Vector2i(16, 16) != icon_image.get_size():
		icon_image.resize(16, 16, Image.INTERPOLATE_LANCZOS)
	
	@warning_ignore("incompatible_ternary")
	tag_database.insert_row(
			"icons",
			{
				"name": icon_name if not icon_name.is_empty() else null,
				"image": icon_image.save_webp_to_buffer()})
	
	var id: int = tag_database.last_insert_rowid
	
	icons[id] = {"name": icon_name, "texture": null}
	icon_created.emit(id)
	
	return id


func delete_icon(icon_id: int) -> void:
	var deleted: bool = icons.erase(icon_id)
	tag_database.delete_rows("icons", "id = " + str(icon_id))
	for cat in icon_category:
		if icon_category[cat]["icon"] == icon_id:
			icon_category[cat]["icon"] = 1
	if deleted:
		icon_deleted.emit(icon_id)


func delete_category(category_id: int) -> void:
	tag_database.delete_rows("categories", "id = " + str(category_id))
	category_deleted.emit(category_id)


func create_category(category_name: String, category_desc: String) -> int:
	@warning_ignore("incompatible_ternary")
	tag_database.insert_row(
		"categories",
		{
			"name": category_name if not category_name.is_empty() else null,
			"description": category_desc if not category_desc.is_empty() else null,
			"icon_id": 1,
			"icon_color": "ffffff"
		})
	
	var cat_id: int = tag_database.last_insert_rowid
	category_created.emit(cat_id)
	return cat_id


func set_category_icon(category_id: int, icon_id: int) -> void:
	if icon_category.has(category_id):
		icon_category[category_id]["icon"] = icon_id
	update_category(category_id, {"icon_id": icon_id})
	category_icon_updated.emit(category_id, icon_id)


func set_category_icon_color(category_id: int, color: String) -> void:
	update_category(category_id, {"icon_color": color})
	if category_id == 1:
		_default_icon_color = Color.from_string(color, Color.WHITE)
	if icon_category.has(category_id):
		icon_category[category_id]["color"] = color
	category_color_updated.emit(category_id, color)


func set_category_name(category_id: int, new_name: String) -> void:
	update_category(category_id, {"name": new_name})


func set_category_desc(category_id: int, new_description: String) -> void:
	update_category(category_id, {"description": new_description})


func set_group_desc(group_id: int, desc: String) -> void:
	tag_database.update_rows(
		"groups",
		"id = " + str(group_id),
		{"description": desc})

# ------------------------------
#endregion


func show_splash() -> void:
	if splash_node != null:
		return
	
	splash_node = CanvasLayer.new()
	splash_node.layer = 2
	
	var new_splash := GifTextureRect.new()
	var new_bg_col := ColorRect.new()
	var cfg: ConfigFile = DataManager.get_app_config()
	var cover: bool = cfg.get_value("Splash", "stretch_cover", true)
	
	new_splash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	new_splash.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	new_splash.size = get_window().size
	new_splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	new_bg_col.color = Color(0.165, 0.169, 0.176)
	new_bg_col.show_behind_parent = true
	new_bg_col.size = new_splash.size
	new_bg_col.mouse_filter = Control.MOUSE_FILTER_PASS
	new_bg_col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var splash_path: String = ""
	
	var splash_file: String = cfg.get_value("Splash", "file", "")
	if not splash_file.is_empty():
		var ext: String = splash_file.get_extension().to_lower()
		if ext == "webp" or ext == "gif":
			var full_path: String = ProjectSettings.globalize_path(
					"user://".path_join(splash_file))
			if FileAccess.file_exists(full_path):
				splash_path = full_path
	
	if splash_path.is_empty():
		splash_path = "res://textures/splash.png"
	
	var animated: bool = splash_path.get_extension().to_lower() == "gif"
	if animated:
		var frames: SpriteFrames = GifManager.sprite_frames_from_file(splash_path)
		new_splash.gif = frames
	else:
		if splash_path.begins_with("res://"):
			new_splash.texture = load(splash_path)
		else:
			var img: Image = Image.load_from_file(splash_path)
			if img != null:
				var tex: ImageTexture = ImageTexture.create_from_image(img)
				new_splash.texture = tex
			else:
				new_splash.texture = load(splash_path)
	
	new_splash.add_child(new_bg_col)
	splash_node.add_child(new_splash)
	add_child(splash_node)
	splash_node.set_meta(&"show_time", Time.get_ticks_msec())
	if animated:
		new_splash.play()


func get_splash_display_time() -> float:
	if splash_node == null or not splash_node.has_meta(&"show_time"):
		return 0.0
	
	var start_msec: int = splash_node.get_meta(&"show_time")
	return float(Time.get_ticks_msec() - start_msec) / 1000.0


static func using_custom_splash() -> bool:
	var cfg: ConfigFile = get_app_config()
	var file: String = cfg.get_value("Splash", "file", "custom_splash.webp")
	if file.is_empty():
		return false
	
	var full_path: String = ProjectSettings.globalize_path("user://".path_join(file))
	return FileAccess.file_exists(full_path)


static func set_splash_file(file: String) -> void:
	var cfg: ConfigFile = ConfigFile.new()
	var path: String = ProjectSettings.globalize_path(APP_CONFIG_PATH)
	if FileAccess.file_exists(path):
		cfg.load(path)
	else:
		cfg.set_value("Splash", "duration", 2.0)
		cfg.set_value("Splash", "stretch_cover", true)
	cfg.set_value("Splash", "file", file)
	cfg.save(path)


static func resize_image_to_constraints(image: Image) -> Image:
	const target_size: Vector2i = Vector2i(1280, 720)
	var original_size: Vector2i = image.get_size()
	
	# --- Step 1: Check if the image should be returned as is ---
	# Return as is if EITHER the width is already <= target_width, OR the height is already <= target_height.
	#if original_size.x <= target_size.x or original_size.y <= target_size.y:
		#return image
	
	if original_size.x <= target_size.x or original_size.y <= target_size.y: # This should perform both comparisons
		return image
	
	# --- Step 2: If we reach here, BOTH original_width > target_width AND original_height > target_height.
	# We MUST resize (downscale).
	# The goal is now to ensure the new dimensions are AT LEAST 1280x720.
	# This means we identify which dimension is "more" oversized relative to the 16:9 target aspect.
	
	var new_size: Vector2i = Vector2i.ZERO
	
	var target_aspect: float = float(target_size.x) / float(target_size.y) # 1280 / 720 = 1.777...
	var original_aspect: float = float(original_size.x) / float(original_size.y)
	
	if original_aspect > target_aspect:
		# Original image is "wider" (more landscape) than 16:9.
		# To make sure it covers 1280x720, we scale based on HEIGHT to bring it to 720.
		# The width will then proportionally be >= 1280.
		new_size.y = target_size.y
		new_size.x = roundi(original_size.x * (float(target_size.y) / float(original_size.y)))
	else:
		# Original image is "taller" (more portrait) or has the same aspect as 16:9.
		# To make sure it covers 1280x720, we scale based on WIDTH to bring it to 1280.
		# The height will then proportionally be >= 720.
		new_size.x = target_size.x
		new_size.y = roundi(original_size.y * (float(target_size.x) / float(original_size.x)))
	
	# Create a duplicate of the image to perform resizing
	var resized_image: Image = image.duplicate()
	resized_image.resize(new_size.x, new_size.y, Image.INTERPOLATE_LANCZOS)
	
	return resized_image


func hide_splash() -> void:
	if splash_node == null:
		return
	var target: GifTextureRect = splash_node.get_child(0)
	var tween: Tween = create_tween()
	tween.tween_property(
			target,
			^"modulate",
			Color.TRANSPARENT,
			0.5)
	await tween.finished
	if target.gif != null:
		target.stop()
	splash_node.queue_free()
	splash_node = null


func is_online_version_higher(local: Array[int], online: Array[int]) -> bool:
	var max_length = max(local.size(), online.size())
	local.resize(max_length)
	online.resize(max_length)
	
	for i in range(max_length):
		if local[i] < online[i]:
			return true # Online is higher
		elif local[i] > online[i]:
			return false # Local is higher
	
	return false # Versions are equal


func get_database_stats() -> Dictionary:
	var return_dict: Dictionary = {
		"tag_count": 0,
		"data_count": 0}
	
	tag_database.query(
		"SELECT 
		(SELECT COUNT(*) FROM tags) as tag_count, 
		(SELECT COUNT(*) FROM data) as data_count;")
	
	var result := tag_database.query_result
	
	if result.is_empty():
		return return_dict
	else:
		return_dict["tag_count"] = result[0]["tag_count"]
		return_dict["data_count"] = result[0]["data_count"]
		return return_dict


func log_message(message: String, log_level: LogLevel) -> void:
	var log_msg: String = str("[", Time.get_time_string_from_system(), "]")
	
	match log_level:
		LogLevel.INFO:
			log_msg += "[INFO] " + message
			print(log_msg)
		LogLevel.WARNING:
			log_msg += "[WARNING] " + message
			push_warning(log_msg)
		LogLevel.ERROR:
			log_msg += "[ERROR] " + message
			push_error(log_msg)
	
	message_logged.emit(log_msg)


func log_silent(message: String, log_level: LogLevel = LogLevel.INFO) -> void:
	var log_msg: String = str("[", Time.get_time_string_from_system(), "]")
	
	match log_level:
		LogLevel.INFO:
			log_msg += "[INFO] " + message
			print(log_msg)
		LogLevel.WARNING:
			log_msg += "[WARNING] " + message
			push_warning(log_msg)
		LogLevel.ERROR:
			log_msg += "[ERROR] " + message
			push_error(log_msg)


static func _escape_like_pattern(text: String) -> String:
	return text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
