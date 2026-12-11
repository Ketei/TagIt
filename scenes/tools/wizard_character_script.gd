extends TagItTool


const PORT_CONFIRMATION_DIALOG = preload("res://scenes/dialogs/fetcher_confirmation_dialog.tscn")
const CHAR_CURRENT_VERSION: int = 1
var current_selected: TreeItem = null:
	set(new_current):
		current_selected = new_current
		var unblocked: bool = current_selected != null
		body_properties_window.menu_enabled = unblocked
		character_clothing.root_visible = unblocked
		traits_tree.get_root().collapsed = not unblocked
		species_ln_edt.editable = unblocked
		body_opt_btn.disabled = not unblocked
		gender_opt_btn.disabled = not unblocked
		lore_gender_opt.disabled = not unblocked
		age_opt_btn.disabled = not unblocked
		lore_age_opt_btn.disabled = not unblocked
var data_store: TagItStorage = null
var color_node: TreeItem = null

var character_clothing: WizardClothingTree

@onready var character_tree: Tree = $MainPanel/MainContainer/CharactersContainer/CharacterTree
@onready var char_label: Label = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/CharacterContainer/CharLabel
@onready var species_ln_edt: LineEdit = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/BodyMainContainer/SpeciesContainer/SpeciesLnEdt

@onready var gender_opt_btn: OptionButton = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/GenderContainer/VisibleGContainer/GenderOptBtn
@onready var lore_gender_opt: OptionButton = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/GenderContainer/LoreGContainer/LoreGenderOpt

@onready var age_opt_btn: OptionButton = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/AgeContainer/VisibleContainer/AgeOptBtn
@onready var lore_age_opt_btn: OptionButton = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/AgeContainer/LoreContainer/LoreAgeOptBtn
@onready var body_opt_btn: OptionButton = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/BodyMainContainer/BodyContainer/BodyOptBtn

@onready var traits_tree: Tree = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerB/TraitsContainer/TraitsTree

@onready var new_character_button: Button = $MainPanel/MainContainer/CharactersContainer/HeaderContainer/NewCharacterButton
@onready var wizard_checkboxes: Control = $WizardCheckboxes
@onready var character_opt_menu: MenuButton = $MainPanel/MainContainer/CharactersContainer/HeaderContainer/CharacterOptMenu

@onready var body_properties_window: WizardBodyPropertiesGUI = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerA/ColorsContainer/MainWindow


func _init() -> void:
	tool_id = "wizard_character"
	tool_description = "Create character presets for the Wizard."
	requires_save = true


func _ready() -> void:
	var clothing_container: VBoxContainer = $MainPanel/MainContainer/DataPanel/MainDataContainer/DataContainerB/ClothingContainer
	character_clothing = WizardClothingTree.new()
	character_clothing.root_visible = false
	clothing_container.add_child(character_clothing)
	
	character_tree.create_item()
	traits_tree.create_item()
	
	traits_tree.set_column_title(0, "Visible Body Trait")
	
	data_store = TagItStorage.get_storage()
	
	for character_tag in data_store.get_characters(true):
		add_character(character_tag)
	
	lore_gender_opt.add_item("N/A", 0)
	lore_gender_opt.set_item_metadata(0, "")
	
	var idx: int = -1
	var lore_idx: int = 0
	var gender_menu: PopupMenu = gender_opt_btn.get_popup()
	var lore_gender_menu: PopupMenu = lore_gender_opt.get_popup()
	
	for gender:String in TagItWizard.GENDERS.keys():
		idx += 1
		gender_opt_btn.add_icon_item(
				load(TagItWizard.GENDERS[gender]["icon"]),
				TagItWizard.GENDERS[gender]["title"],
				idx)
		if gender != "ambiguous_gender":
			lore_idx += 1
			lore_gender_opt.add_icon_item(
					load(TagItWizard.GENDERS[gender]["icon"]),
					TagItWizard.GENDERS[gender]["title"],
					lore_idx)
			lore_gender_opt.set_item_metadata(lore_idx, gender)
		
		gender_opt_btn.set_item_metadata(idx, gender)
		
		if TagItWizard.GENDERS[gender].has("tooltip"):
			gender_menu.set_item_tooltip(
					idx,
					TagItWizard.GENDERS[gender]["tooltip"])
			if gender != "ambiguous_gender":
				lore_gender_menu.set_item_tooltip(
						lore_idx,
						TagItWizard.GENDERS[gender]["tooltip"])
	
	idx = 0
	lore_age_opt_btn.add_item("N/A", 0)
	lore_age_opt_btn.set_item_metadata(0, "")
	var age_menu: PopupMenu = age_opt_btn.get_popup()
	var lore_age_menu: PopupMenu = lore_age_opt_btn.get_popup()
	
	for age_id in TagItWizard.AGES.keys():
		idx += 1
		age_opt_btn.add_item(TagItWizard.AGES[age_id]["title"], idx)
		lore_age_opt_btn.add_item(TagItWizard.AGES[age_id]["title"], idx)
		age_opt_btn.set_item_metadata(idx - 1, age_id)
		lore_age_opt_btn.set_item_metadata(idx, age_id)
		if TagItWizard.AGES[age_id].has("tooltip") and not TagItWizard.AGES[age_id]["tooltip"].is_empty():
			age_menu.set_item_tooltip(idx - 1, TagItWizard.AGES[age_id]["tooltip"])
			lore_age_menu.set_item_tooltip(idx, TagItWizard.AGES[age_id]["tooltip"])
	
	idx = -1
	
	var body_menu: PopupMenu = body_opt_btn.get_popup()
	for body_id in TagItWizard.BODIES.keys():
		body_opt_btn.add_item(TagItWizard.BODIES[body_id]["title"])
		body_opt_btn.set_item_metadata(idx, body_id)
		if TagItWizard.BODIES[body_id].has("tooltip") and not TagItWizard.BODIES[body_id]["tooltip"].is_empty():
			body_menu.set_item_tooltip(idx, TagItWizard.BODIES[body_id]["tooltip"])
	body_opt_btn.select(0)
	
	for body_trait in TagItWizard.BODY_TRAITS:
		var new_trait: TreeItem = traits_tree.get_root().create_child()
		new_trait.set_cell_mode(0, TreeItem.CELL_MODE_CHECK)
		new_trait.set_text(0, body_trait["title"])
		new_trait.set_editable(0, true)
		new_trait.set_metadata(0, body_trait["tag"])
		if body_trait.has("tooltip") and not body_trait["tooltip"].is_empty():
			new_trait.set_tooltip_text(0, body_trait["tooltip"])
	
	gender_opt_btn.select(0)
	lore_gender_opt.select(0)
	age_opt_btn.select(4)
	lore_age_opt_btn.select(0)
	
	traits_tree.get_root().collapsed = true
	
	character_clothing.item_edited.connect(_on_clothing_item_edited)
	character_tree.item_selected.connect(_on_item_selected)
	new_character_button.pressed.connect(_on_new_character_pressed)
	gender_opt_btn.item_selected.connect(_on_something_changed)
	lore_gender_opt.item_selected.connect(_on_something_changed)
	age_opt_btn.item_selected.connect(_on_something_changed)
	lore_age_opt_btn.item_selected.connect(_on_something_changed)
	species_ln_edt.text_changed.connect(_on_something_changed)
	#body_texture_tree.item_edited.connect(_on_something_changed)
	#body_texture_tree.item_edited.connect(_on_body_setting_edited)
	traits_tree.item_edited.connect(_on_something_changed)
	
	#body_texture_tree.button_clicked.connect(_on_property_button_clicked)
	wizard_checkboxes.data_selected.connect(_on_data_changed.bind(true))
	wizard_checkboxes.data_deselected.connect(_on_data_changed.bind(false))
	
	character_opt_menu.get_popup().id_pressed.connect(_on_characters_option_pressed)


func _on_property_button_clicked(item: TreeItem, _column: int, id: int, _mouse_button_index: int) -> void:
	if 0 < id:
		wizard_checkboxes.set_mode(id)
		wizard_checkboxes.set_boxes_text(item.get_parent().get_text(0).to_lower(), false)
		wizard_checkboxes.uncheck_boxes()
		wizard_checkboxes.set_boxes_checked(item.get_metadata(1)["selected_ids"], true)
		wizard_checkboxes.show_box(get_local_mouse_position() - Vector2(20, 20))
		color_node = item


func _on_data_changed(data_type: int, key_selected: String, select: bool) -> void:
	if color_node == null:
		return
	var items: Array[String] = color_node.get_metadata(1)["selected_ids"]
	if select:
		items.append(key_selected)
	else:
		items.erase(key_selected)
	var type_text: String = ""
	
	match data_type:
		1:
			type_text = "color"
		2:
			type_text = "pattern"
		3:
			type_text = "marking"
		4:
			type_text = "tattoo"
		5:
			type_text = "horn"
		6:
			type_text = "spike"
		7:
			type_text = "ridge"
		8:
			type_text = "teeth trait"
		9:
			type_text = "tongue trait"
		10:
			type_text = "location"
		11:
			type_text = "nipple trait"
		12:
			type_text = "areola trait"
		13:
			type_text = "frill location"
		14:
			type_text = "penis texture"
		15:
			type_text = "penis trait"
		16:
			type_text = "anus trait"
		17:
			type_text = "claw location"
		18:
			type_text = "thigh trait"
	
	color_node.set_text(1, str(items.size(), " ", type_text, "" if items.size() == 1 else "s", " selected"))



func input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action(&"ui_text_delete") and character_tree.get_selected() != null and not event.is_echo():
			var clear: bool = current_selected == character_tree.get_selected()
			data_store.erase_character(character_tree.get_selected().get_text(0))
			character_tree.get_selected().free()
			if clear:
				clear_fields()
				current_selected = null
			something_changed.emit()
			get_viewport().set_input_as_handled()


func _on_something_changed(_arg: Variant = null) -> void:
	something_changed.emit()


func _on_new_character_pressed() -> void:
	var popup_thing: ConfirmationDialog = preload("res://scenes/dialogs/unique_line_dialog.tscn").instantiate()
	popup_thing.placeholder_text = "New character tag"
	popup_thing.title = "Create Character..."
	popup_thing.blacklist = get_names()
	add_child(popup_thing)
	popup_thing.show()
	popup_thing.focus_main()
	var new_character: Array = await popup_thing.dialog_confirmed
	if new_character[0]:
		add_character(new_character[1], true)
		_on_something_changed()
	popup_thing.queue_free()


func _on_clothing_item_edited() -> void:
	_on_something_changed()


func _on_characters_option_pressed(id: int) -> void:
	if id == 0: # Import
		var new_import_dialog := FileDialog.new()
		new_import_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		new_import_dialog.access = FileDialog.ACCESS_FILESYSTEM
		new_import_dialog.add_filter("*.json", "JSON Files")
		new_import_dialog.use_native_dialog = true
		new_import_dialog.file_selected.connect(_on_import_characters_finished.bind(new_import_dialog, true))
		new_import_dialog.canceled.connect(_on_import_characters_finished.bind("", new_import_dialog, false))
		add_child(new_import_dialog)
		new_import_dialog.show()
	else: # Export
		var list_window := PORT_CONFIRMATION_DIALOG.instantiate()
		var characters: Array[String] = []
		
		for character_tag in data_store.get_characters(true):
			characters.append(character_tag)
		
		list_window.title = "Select Characters"
		list_window.ok_button_text = "Export"
		add_child(list_window)
		list_window.load_tags(characters)
		list_window.show()
		
		var selection: Array[String] = await list_window.tags_selected
		if not selection.is_empty():
			var export_chars: Array[TagItStorage.WizardCharacter] = []
			for tag in selection:
				var chara: TagItStorage.WizardCharacter = data_store.get_character(tag)
				if chara == null:
					continue
				export_chars.append(chara)
			
			var chars_json: Dictionary = {}
			
			for character in export_chars:
				var char_data: Dictionary = {}
				char_data["_version"] = CHAR_CURRENT_VERSION
				char_data["body_type"] = character.body_type
				char_data["species"] = character.species
				char_data["gender"] = character.gender
				char_data["gender_lore"] = character.gender_lore
				char_data["age"] = character.age
				char_data["age_lore"] = character.age_lore
				char_data["apparel"] = character.apparel
				char_data["traits"] = character.traits
				char_data["properties"] = character.properties
				
				chars_json[character.character_tag] = char_data
			
			var new_file_dialog := FileDialog.new()
			new_file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
			new_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
			new_file_dialog.add_filter("*.json", "JSON Files")
			new_file_dialog.use_native_dialog = true
			new_file_dialog.file_selected.connect(on_file_finished.bind(new_file_dialog, chars_json, true))
			new_file_dialog.canceled.connect(on_file_finished.bind("", new_file_dialog, {}, false))
			add_child(new_file_dialog)
			new_file_dialog.show()
		
		list_window.queue_free()


func on_file_finished(path: String, dialog: FileDialog, data: Dictionary, success: bool) -> void:
	if success:
		var text: String = JSON.stringify(data, "\t")
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if file != null:
			file.store_string(text)
			file.close()
		else:
			SingletonManager.TagIt.log_message(
					"[TOOLS/WzCh] There was an error while creating the file at: " + path,
					DataManager.LogLevel.ERROR)
	dialog.queue_free()


func traits_to_latest(data: Dictionary, current_version: int) -> Dictionary:
	var fixed_data: Dictionary = {}
	if current_version == 0:
		var trait_map: Dictionary = {}
		for trait_section in TagItWizard.BODY_TRAITS:
			trait_map[trait_section["title"]] = trait_section["tag"]
		
		for data_key in data:
			if typeof(data_key) != TYPE_STRING or not trait_map.has(data_key) or typeof(data[data_key]) != TYPE_BOOL:
				continue
			fixed_data[trait_map[data_key]] = data[data_key]
	
	return fixed_data


func body_to_latest(body_int: int) -> String:
	match body_int:
		0:
			return "anthro"
		1:
			return "semi_anthro"
		2:
			return "semi_feral"
		3:
			return "feral"
		4:
			return "human"
		5:
			return "human_like"
		6:
			return "taur"
		_:
			return "anthro"


func gender_to_latest(gender_int: int, _current_version: int) -> String:
	match gender_int:
		0:
			return "male"
		1:
			return "female"
		2:
			return "ambiguous_gender"
		3:
			return "andro"
		4:
			return "gyno"
		5:
			return "herm"
		6:
			return "male_herm"
		_:
			return ""


func clothing_to_latest(data: Dictionary, current_version: int) -> Dictionary:
	var fixed_data: Dictionary = {}
	if current_version == 0:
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
		var key_map: Dictionary = {}
		
		for apparel_section in CLOTHING:
			var clothing: Dictionary = {}
			for clothing_piece in apparel_section["options"]:
				clothing[clothing_piece["title"]] = clothing_piece["tag"]
			
			key_map[apparel_section["section"]] = {
				"id": apparel_section["tag"],
				"options": clothing.duplicate()}
		
		for apparel_section in data:
			if typeof(apparel_section) != TYPE_STRING:
				continue
			
			if not key_map.has(apparel_section):
				continue
			
			if typeof(data[apparel_section]) != TYPE_DICTIONARY:
				continue
			
			if not data[apparel_section].has_all(["active", "subtypes"]):
				continue
			
			if typeof(data[apparel_section]["active"]) != TYPE_BOOL:
				continue
			
			if typeof(data[apparel_section]["subtypes"]) != TYPE_DICTIONARY:
				continue
			
			var subtype_data: Dictionary = {}
			
			for subtype_title in data[apparel_section]["subtypes"]:
				if typeof(subtype_title) != TYPE_STRING:
					continue
				
				if not key_map[apparel_section]["options"].has(subtype_title):
					continue
				
				if typeof(data[apparel_section]["subtypes"][subtype_title]) != TYPE_BOOL:
					continue
				
				subtype_data[key_map[apparel_section]["options"][subtype_title]] = data[apparel_section]["subtypes"][subtype_title]
			
			var new_section: Dictionary = {
				"active": data[apparel_section]["active"],
				"subtypes": subtype_data.duplicate()}

			fixed_data[key_map[apparel_section]["id"]] = new_section.duplicate()
	
	return fixed_data


func age_to_latest(age: int, lore: bool = false) -> String:
	if lore:
		age -= 1
	match age:
		-1:
			return ""
		0:
			return "baby"
		1:
			return "toddler"
		2:
			return "child"
		3:
			return "adolescent"
		4:
			return "adult"
		5:
			return "mature"
		6:
			return "elder"
		_:
			return "adult"


func _on_import_characters_finished(path: String, dialog: FileDialog, success: bool) -> void:
	dialog.queue_free()
	
	if not success:
		return
	
	var file_string: String = FileAccess.get_file_as_string(path)
	if file_string.is_empty():
		SingletonManager.TagIt.log_message(
				"[TOOLS/WzCh] There was an error while loading the file at: " + path,
				DataManager.LogLevel.ERROR)
		return
	
	var json_result: Variant = JSON.parse_string(file_string)
	
	if json_result == null:
		SingletonManager.TagIt.log_message(
			"[TOOLS/WzCh] There was an error while parsing the file at: " + path,
			DataManager.LogLevel.ERROR)
		return
	if typeof(json_result) != TYPE_DICTIONARY:
		SingletonManager.TagIt.log_message(
				"[TOOLS/WzCh] Wrong JSON formatting of file: " + path,
				DataManager.LogLevel.ERROR)
		return
	
	for character_id in json_result:
		if typeof(character_id) != TYPE_STRING or typeof(json_result[character_id]) != TYPE_DICTIONARY or data_store.has_character(character_id):
			continue
		var data: Dictionary = json_result[character_id]
		var character := TagItStorage.WizardCharacter.new()
		character.character_tag = character_id
		
		if data.has("body_type"):
			var bod_type: int = typeof(data["body_type"])
			if bod_type == TYPE_STRING:
				select_body(data["body"])
			elif bod_type == TYPE_INT or bod_type == TYPE_FLOAT:
				select_body(body_to_latest(data["body_type"]))
		
		if data.has("species") and typeof(data["species"]) == TYPE_STRING:
			character.species = data["species"]
		
		if data.has("gender"):
			var g_type: int = typeof(data["gender"])
			if g_type == TYPE_STRING:
				select_gender(data["gender"])
			elif g_type == TYPE_INT or g_type == TYPE_FLOAT:
				select_gender(
						gender_to_latest(data["gender"], data["_version"]))
		
		if data.has("gender_lore"):
			var lore_type: int = typeof(data["gender_lore"])
			if lore_type == TYPE_STRING:
				select_gender(data["gender"])
			elif lore_type == TYPE_INT or lore_type == TYPE_FLOAT:
				select_gender(
						gender_to_latest(data["gender_lore"], data["_version"]))
		
		if data.has("age"):
			var age_type: int = typeof(data["age"])
			if age_type == TYPE_STRING:
				select_age(data["age"])
			elif age_type == TYPE_INT or age_type == TYPE_FLOAT:
				select_age(age_to_latest(data["age"]))
		
		if data.has("age_lore"):
			var g_lore: int = typeof(data["age_lore"])
			if g_lore == TYPE_STRING:
				select_age_lore(data["age_lore"])
			elif g_lore == TYPE_INT or g_lore == TYPE_FLOAT:
				select_age_lore(age_to_latest(data["age_lore"], true))
		
		if data.has("apparel") and typeof(data["apparel"]) == TYPE_DICTIONARY:
			if data["_version"] == CHAR_CURRENT_VERSION:
				character.set_apparel(data["apparel"])
			else:
				character.set_apparel(
						clothing_to_latest(
								data["apparel"],
								data["_version"]))
		
		if data.has("traits") and typeof(data["traits"]) == TYPE_DICTIONARY:
			if data["_version"] == CHAR_CURRENT_VERSION:
				character.set_traits(data["traits"])
			else:
				character.set_traits(
						traits_to_latest(
								data["traits"],
								data["_version"]))
		
		if data.has("properties") and typeof(data["properties"]) == TYPE_DICTIONARY:
			character.set_properties(data["properties"])
		
		var idx: int = data_store.set_character(character)
		add_character(character_id, idx)
	
	var finished_dialog := preload("res://scenes/dialogs/message_accept_dialog.gd").new()
	finished_dialog.title = "Success!"
	finished_dialog.message = "Characters Imported"
	add_child(finished_dialog)
	finished_dialog.show()
	await finished_dialog.dialog_finished
	finished_dialog.queue_free()
	if not json_result.is_empty():
		something_changed.emit()


func clear_clothing() -> void:
	character_clothing.reset_state()


func clear_traits() -> void:
	for trait_item in traits_tree.get_root().get_children():
		trait_item.set_checked(0, false)


func clear_body_settings() -> void:
	body_properties_window.clear()


func clear_fields() -> void:
	clear_clothing()
	clear_traits()
	clear_body_settings()
	char_label.text = ""
	species_ln_edt.text = ""
	body_opt_btn.select(0)
	gender_opt_btn.select(0)
	lore_gender_opt.select(0)
	age_opt_btn.select(4)
	lore_age_opt_btn.select(0)


func add_character(character_tag: String, select: bool = false) -> void:
	var new_character: TreeItem = character_tree.get_root().create_child()
	new_character.set_cell_mode(0, TreeItem.CELL_MODE_STRING)
	new_character.set_text(0, character_tag)
	
	if select:
		new_character.select(0)


func has_character(character_tag: String) -> bool:
	for character in character_tree.get_root().get_children():
		if character.get_text(0) == character_tag:
			return true
	return false


func load_character(character_tag: String) -> void:
	var data: TagItStorage.WizardCharacter = data_store.get_character(character_tag)
	if data == null:
		return
	
	char_label.text = Strings.title_case(data.character_tag)
	species_ln_edt.text = data.species
	select_body(data.body_type)
	select_gender(data.gender)
	select_gender_lore(data.gender_lore)
	select_age(data.age)
	select_age_lore(data.age_lore)
	
	clear_body_settings()
	
	body_properties_window.set_state(data.properties)
	
	for trait_enabled in traits_tree.get_root().get_children():
		var use_trait: bool = data.traits.get(trait_enabled.get_metadata(0), false)
		trait_enabled.set_checked(
				0,
				use_trait)
	
	character_clothing.set_state(data.apparel)


func get_names() -> PackedStringArray:
	var names := PackedStringArray()
	for character in character_tree.get_root().get_children():
		names.append(character.get_text(0))
	return names


func save_character():
	var properties: Dictionary[String, Dictionary] = body_properties_window.get_state()
	
	var used_clothings: Dictionary[String, Dictionary] = character_clothing.get_state()
	
	var body_traits: Dictionary[String, bool] = {}
	
	for body_trait in traits_tree.get_root().get_children():
		if body_trait.is_checked(0):
			body_traits[body_trait.get_metadata(0)] = true
	
	var new_sheet: TagItStorage.WizardCharacter = TagItStorage.get_empty_character()
	new_sheet.character_tag = current_selected.get_text(0)
	new_sheet.body_type = body_opt_btn.get_item_metadata(body_opt_btn.selected)
	new_sheet.species = species_ln_edt.text.strip_edges().to_lower()
	new_sheet.gender = gender_opt_btn.get_item_metadata(gender_opt_btn.selected)
	new_sheet.gender_lore = lore_gender_opt.get_item_metadata(lore_gender_opt.selected)
	new_sheet.age = age_opt_btn.get_item_metadata(age_opt_btn.selected)
	new_sheet.age_lore = lore_age_opt_btn.get_item_metadata(lore_age_opt_btn.selected)
	new_sheet.apparel = used_clothings
	new_sheet.properties = properties
	new_sheet.traits = body_traits
	
	data_store.set_character(new_sheet)
	
	if current_selected.get_metadata(0) == -1:
		current_selected.set_metadata(0, data_store.character_count() - 1)


func _on_item_selected() -> void:
	if current_selected != null:
		save_character()
	
	current_selected = character_tree.get_selected()
	var tag: String = current_selected.get_text(0)
	
	if data_store.has_character(tag):
		load_character(tag)
	else:
		clear_fields()
		char_label.text = Strings.title_case(tag)


func select_gender(gender_id: String) -> void:
	if gender_id.is_empty():
		gender_opt_btn.select(0)
	else:
		for gender_idx in range(gender_opt_btn.item_count):
			if gender_opt_btn.get_item_metadata(gender_idx) == gender_id:
				gender_opt_btn.select(gender_idx)
				break


func select_gender_lore(gender_id: String) -> void:
	for gender_idx in range(lore_gender_opt.item_count):
		if lore_gender_opt.get_item_metadata(gender_idx) == gender_id:
			lore_gender_opt.select(gender_idx)
			break


func select_body(body_id: String) -> void:
	for idx in range(body_opt_btn.item_count):
		if body_opt_btn.get_item_metadata(idx) == body_id:
			body_opt_btn.select(idx)
			break


func select_age(age_id: String) -> void:
	if age_id.is_empty():
		age_opt_btn.select(0)
	else:
		for idx in range(age_opt_btn.item_count):
			if age_opt_btn.get_item_metadata(idx) == age_id:
				age_opt_btn.select(idx)
				break


func select_age_lore(age_id: String) -> void:
	for idx in range(lore_age_opt_btn.item_count):
		if lore_age_opt_btn.get_item_metadata(idx) == age_id:
			lore_age_opt_btn.select(idx)
			break


func on_save_pressed() -> void:
	if current_selected != null:
		save_character()
	data_store.save()
