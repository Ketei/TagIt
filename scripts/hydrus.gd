class_name HydrusWorker
extends Node


signal create_frames(frame_data: Dictionary)
signal frames_created(frames_res: ImageFrames)
signal frames_loading_finished
signal signal_close
signal _hydrus_connection_success(result: bool)

signal full_image_loaded(image: SpriteFrames, is_animated: bool)
signal load_full_image(image_data: PackedByteArray, image_format: String)
signal work_finished

const HEADER: String = "Hydrus-Client-API-Access-Key:"
const LOCAL_ADDRESS: String = "http://127.0.0.1:%d/"

var _trying_hydryus_connection: bool = false
var working: int = 0:
	set(work_value):
		working = work_value
		if working == 0:
			work_finished.emit()
var close_signaled: bool = false


@onready var hydrus_requester: HTTPRequest = $"../HydrusRequester"


static func parse_hydrus_headers(headers_array: PackedStringArray) -> Dictionary:
	var _headers: Dictionary = {}
	for item in headers_array:
		var elements = item.split(":")
		_headers[elements[0].strip_edges().to_lower()] = elements[1].strip_edges()
	return _headers


func _ready():
	create_frames.connect(create_image_texture)
	load_full_image.connect(load_full)
	signal_close.connect(_on_close_signaled)


func _on_close_signaled() -> void:
	close_signaled = true


func get_hydrus_headers(key: String = SingletonManager.TagIt.settings.hydrus_key) -> PackedStringArray:
	return PackedStringArray([HEADER + key])


func create_image_texture(frame_data: Dictionary) -> void:
	working += 1
	
	for image_id in frame_data:
		if close_signaled:
			break
		var image := Image.new()
		var return_texture: SpriteFrames = null
		if frame_data[image_id]["format"] == "jpeg" or frame_data[image_id]["format"] == "jpg":
			image.load_jpg_from_buffer(frame_data[image_id]["data"])
			image.generate_mipmaps()
			return_texture = SpriteFrames.new()
			var frame_texture: Texture2D = ImageTexture.create_from_image(image)
			return_texture.add_frame("default", frame_texture)
		elif frame_data[image_id]["format"] == "png":
			image.load_png_from_buffer(frame_data[image_id]["data"])
			image.generate_mipmaps()
			return_texture = SpriteFrames.new()
			var frame_texture: Texture2D = ImageTexture.create_from_image(image)
			return_texture.add_frame(&"default", frame_texture)
		elif frame_data[image_id]["format"] == "gif":
			return_texture = GifManager.sprite_frames_from_buffer(frame_data[image_id]["data"])
			return_texture.rename_animation(&"gif", &"default")
	
		frames_created.emit(return_texture, image_id)
	
	working -= 1
	frames_loading_finished.emit()


func load_full(image_data: PackedByteArray, image_format: String) -> void:
	working += 1
	var image := Image.new()
	var return_texture: SpriteFrames = null
	var animated: bool = false
	
	if image_format == "jpeg" or image_format == "jpg":
		image.load_jpg_from_buffer(image_data)
		image.generate_mipmaps()
		return_texture = SpriteFrames.new()
		var frame_texture: Texture2D = ImageTexture.create_from_image(image)
		return_texture.add_frame(&"default", frame_texture)
	elif image_format == "png":
		image.load_png_from_buffer(image_data)
		image.generate_mipmaps()
		return_texture = SpriteFrames.new()
		var frame_texture: Texture2D = ImageTexture.create_from_image(image)
		return_texture.add_frame(&"default", frame_texture)
	elif image_format == "webp":
		image.load_webp_from_buffer(image_data)
		image.generate_mipmaps()
		return_texture = SpriteFrames.new()
		var texture: Texture2D = ImageTexture.create_from_image(image)
		return_texture.add_frame(&"default", texture)
	elif image_format == "gif":
		return_texture = GifManager.sprite_frames_from_buffer(image_data)
		animated = true
	full_image_loaded.emit(return_texture, animated)
	working -= 1


func connect_to_hydrus(port: int, key: String) -> bool:
	if _trying_hydryus_connection:
		return await _hydrus_connection_success
	
	_trying_hydryus_connection = true
	
	var ip_address: String = LOCAL_ADDRESS % port
	var url: String = ip_address.path_join("verify_access_key")
	
	hydrus_requester.request(url, get_hydrus_headers(key))
	var response: Array = await hydrus_requester.request_completed
	
	var headers = parse_hydrus_headers(response[2])
	
	if response[0] != OK:
		SingletonManager.TagIt.log_message(
				"Hydrus Response: " + str(response[0]),
				SingletonManager.TagIt.LogLevel.INFO)
	else:
		if headers.server.begins_with("client api"):
			var json = JSON.new()
			json.parse(response[3].get_string_from_utf8())
			var parsed = json.get_data()
			
			if response[1] == 200:
				if parsed["basic_permissions"].has(3.0):
					if SingletonManager.TagIt.settings.hydrus_port != port:
						SingletonManager.TagIt.settings.hydrus_port = port
					if SingletonManager.TagIt.settings.hydrus_key != key:
						SingletonManager.TagIt.settings.hydrus_key = key
					SingletonManager.TagIt.log_message(
							"Successfully connected to Hydrus",
							SingletonManager.TagIt.LogLevel.INFO)
					_hydrus_connection_success.emit(true)
					_trying_hydryus_connection = false
					return true
				else:
					SingletonManager.TagIt.log_message(
						"Key doesn't have Search/Fetch permissions (3)",
						SingletonManager.TagIt.LogLevel.ERROR)
			else:
				SingletonManager.TagIt.log_message(
					"Hydrus Exception: " + str(parsed["error"]) + "\n, " + str(parsed["exception_type"]),
					SingletonManager.TagIt.LogLevel.ERROR)
	
	_trying_hydryus_connection = false
	
	_hydrus_connection_success.emit(false)
	
	return false


func is_connecting() -> bool:
	return _trying_hydryus_connection


func cancel_connection() -> void:
	if not _trying_hydryus_connection:
		return
	hydrus_requester.cancel_request()
	hydrus_requester.request_completed.emit(
			HTTPRequest.RESULT_NO_RESPONSE,
			0,
			PackedStringArray(),
			PackedByteArray())
