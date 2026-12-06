class_name TagItStorage
extends Resource


@export var storage_version: int = 1
@export var characters: Array[Dictionary] = []
@export var character_map: Dictionary[String, Dictionary] = {}


static func get_storage() -> TagItStorage:
	if FileAccess.file_exists("user://data_storage.tres"):
		var res_loader: Resource = load("user://data_storage.tres")
		if res_loader is TagItStorage:
			return res_loader
	
	var new_storage := TagItStorage.new()
	new_storage.storage_version = DataManager.STORAGE_VERSION
	return TagItStorage.new()


static func get_empty_character() -> WizardCharacter:
	return WizardCharacter.new()


static func get_storage_version() -> int:
	return get_storage().storage_version


func character_count() -> int:
	return character_map.size()


func get_characters(sort: bool = false) -> Array[String]:
	var chars: Array[String] = []
	if character_map.is_empty():
		return chars
	chars.assign(character_map.keys())
	if sort:
		chars.sort()
	return chars


func get_character(character_tag: String) -> WizardCharacter:
	if not character_map.has(character_tag):
		return null
	
	var new_character := WizardCharacter.new()
	var data: Dictionary = character_map[character_tag]
	
	new_character.character_tag = data["tag"]
	new_character.species = data["species"]
	
	new_character.body_type = data["body"]
	new_character.gender = data["gender"]
	new_character.gender_lore = data["gender_lore"]
	new_character.age = data["age"]
	new_character.age_lore = data["age_lore"]
	
	new_character.properties.assign(data["body_properties"].duplicate(true))
	new_character.apparel.assign(data["apparel"].duplicate(true))
	new_character.traits.assign(data["traits"].duplicate(true))
	
	return new_character


func set_character(character_data: WizardCharacter) -> bool:
	var tag: String = character_data.character_tag
	if tag.is_empty():
		return false
	var data: Dictionary = {
		"tag": tag,
		"species": character_data.species,
		"body": character_data.body_type,
		"gender": character_data.gender,
		"gender_lore": character_data.gender_lore,
		"age": character_data.age,
		"age_lore": character_data.age_lore,
		"body_properties": character_data.properties.duplicate(true),
		"apparel": character_data.apparel.duplicate(true),
		"traits": character_data.traits.duplicate()} # Traits is [String, bool]
	character_map[tag] = data
	return true


func erase_character(character_tag: String) -> void:
	character_map.erase(character_tag)


func has_character(character_tag: String) -> bool:
	return character_map.has(character_tag)


func save() -> void:
	ResourceSaver.save(
			self,
			"user://data_storage.tres")


class WizardCharacter extends RefCounted:
	var character_tag: String = ""
	var body_type: String = "anthro"
	var species: String = ""
	var age: String = "adult"
	var age_lore: String = ""
	var gender: String = "male"
	var gender_lore: String = ""
	var properties: Dictionary[String, Dictionary] = {}
	var apparel: Dictionary[String, Dictionary] = {}
	var traits: Dictionary[String, bool] = {}
	
	func set_apparel(data: Dictionary) -> void:
		apparel.clear()
		for property in data: # data should have the same structure we're trying to set to apparel
			if typeof(property) != TYPE_STRING or typeof(data[property]) != TYPE_DICTIONARY or not data[property].has_all(["active", "subtypes"]):
				continue
			
			if typeof(data[property]["active"]) != TYPE_BOOL:
				continue
		
			if typeof(data[property]["subtypes"]) != TYPE_DICTIONARY:
				continue
			
			var subtypes: Dictionary[String, bool] = {}
			
			for subtype in data[property]["subtypes"]:
				if typeof(data[property]["subtypes"][subtype]) != TYPE_BOOL:
					continue
				
				subtypes[subtype] = data[property]["subtypes"][subtype]
			
			apparel[property] = {
				"active": data[property]["active"],
				"subtypes": subtypes.duplicate()}
	
	
	func set_traits(data: Dictionary) -> void:
		traits.clear()
		for char_trait in data:
			if typeof(char_trait) != TYPE_STRING or typeof(data[char_trait]) != TYPE_BOOL:
				continue
			traits[char_trait] = data[char_trait]
	
	
	func set_properties(data: Dictionary) -> void:
		properties.clear()
		
		const NUM_TYPES: Array = [TYPE_INT, TYPE_FLOAT]
		var valid_properties: Dictionary = {}
		
		for property in data:
			if typeof(property) != TYPE_STRING or typeof(data[property]) != TYPE_DICTIONARY or not data[property].has_all(["index", "properties", "use"]):
				continue
			if not typeof(data[property]["index"]) in NUM_TYPES or typeof(data[property]["use"]) != TYPE_BOOL or typeof(data[property]["properties"]) != TYPE_ARRAY:
				continue
			
			var new_properties: Array[Dictionary] = []
			
			for given_property in data[property]["properties"]:
				if typeof(given_property) != TYPE_DICTIONARY or not given_property.has_all(["index", "mode", "value"]):
					continue
				if given_property["index"] < 0: #value key is string array
					if typeof(given_property["value"]) != TYPE_ARRAY:
						continue
					var value_property: Array[String] = Array(
							given_property["value"],
							TYPE_STRING,
							&"",
							null)
					var new_property: Dictionary[String, Array] = {"value": value_property}
					new_property.merge(given_property)
					new_properties.append(new_property)
				else:
					if not given_property.has("id") or typeof(given_property["id"]) != TYPE_STRING:
						continue
					match clampi(given_property["mode"], 0, 4) as TreeItem.TreeCellMode:
						TreeItem.CELL_MODE_CHECK:
							var new_property: Dictionary = {
								"value": false if typeof(given_property["value"]) != TYPE_BOOL else given_property["value"]}
							new_property.merge(given_property)
							new_properties.append(new_property)
						TreeItem.CELL_MODE_RANGE:
							if typeof(given_property["value"]) not in NUM_TYPES:
								continue
							var new_property: Dictionary = {
								"value": int(given_property["value"])}
							new_property.merge(given_property)
							new_properties.append(new_property)
			valid_properties[property] = {
				"index": int(data[property]["index"]),
				"use": data[property]["use"],
				"properties": new_properties}
		properties = valid_properties
	
	
	func get_species() -> Array[String]:
		var s: Array[String] = []
		if species.is_empty():
			return s
		
		var uniques: Dictionary[String, Variant] = {}
		for sp in species.split(",", false):
			var clean: String = sp.strip_edges().to_lower()
			if clean.is_empty():
				continue
			uniques[clean] = null
		
		if uniques.is_empty():
			return s
		
		s.assign(uniques.keys())
		return s
