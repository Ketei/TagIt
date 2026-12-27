class_name WizardColorFields
extends Control


signal items_changed


const COLORS: Dictionary = {
	"black": Color(0.17, 0.17, 0.17),
	"blue": Color(0.282, 0.467, 0.741),
	"brown": Color(0.549, 0.341, 0.2),
	"green": Color(0.376, 0.714, 0.416),
	"grey": Color(0.55, 0.55, 0.55),
	"orange": Color(0.96, 0.46, 0.217),
	"pink": Color(0.969, 0.573, 0.663),
	"purple": Color(0.502, 0.365, 0.702),
	"red": Color(0.775, 0.234, 0.307),
	"tan": Color(0.946, 0.655, 0.479),
	"teal": Color(0.259, 0.877, 0.674),
	"white": Color(0.85, 0.85, 0.85),
	"yellow": Color(0.994, 0.763, 0.315)}

var _fields: Dictionary[String, CheckBox] = {}
var _pending_colors: Dictionary[String, Variant] = {}
var _is_built: bool = false


var main_container: VBoxContainer


func _init() -> void:
	var s: Vector2 = Vector2(190, 190)
	size = s
	
	var main_panel: PanelContainer = PanelContainer.new()
	main_panel.add_theme_stylebox_override(&"panel", preload("res://style/wizard_color_stylebox.tres"))
	main_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	main_panel.size = s
	main_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	var scroll: SmoothScrollContainer = SmoothScrollContainer.new()
	scroll.speed = 400
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	
	main_container = VBoxContainer.new()
	main_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	scroll.add_child(main_container)
	main_panel.add_child(scroll)
	add_child(main_panel)


func _ready() -> void:
	visible = false
	set_process(false)


func _process(_delta: float) -> void:
	if not Rect2(Vector2(), size).has_point(get_local_mouse_position()):
		hide_box()
		set_process(false)


func is_color_selected(color: String) -> bool:
	if _pending_colors.has(color):
		return true
	if _fields.has(color):
		return _fields[color].button_pressed
	return false


func _build_fields() -> void:
	if _is_built:
		return
	_is_built = true
	
	for color: String in COLORS:
		var new_check: CheckBox = CheckBox.new()
		var new_color: ColorRect = ColorRect.new()
		
		new_check.name = StringName(color) + &"ChkBx"
		new_check.text = color
		new_check.custom_minimum_size.y = 32.0
		new_check.size = Vector2(190, 32)
		new_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		new_check.button_pressed = _pending_colors.has(color)
		new_check.toggled.connect(_on_color_toggled)
		
		new_check.add_child(new_color)
		new_color.name = &"ColorBox"
		new_color.color = COLORS[color]
		new_color.custom_minimum_size = Vector2(28.0, 28.0)
		new_color.mouse_filter = Control.MOUSE_FILTER_IGNORE
		new_color.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		new_color.anchor_left = 1.0
		new_color.anchor_right = 1.0
		new_color.anchor_bottom = 0.5
		new_color.anchor_top = 0.5
		new_color.offset_left = -28
		new_color.offset_top = -14
		new_color.offset_right = 0
		new_color.offset_bottom = 14
		new_color.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		new_color.grow_vertical = Control.GROW_DIRECTION_BOTH
		
		main_container.add_child(new_check)
		
		_fields[color] = new_check
	
	_pending_colors.clear()


func _on_color_toggled(_toggle: bool) -> void:
	items_changed.emit()


func get_colors_enabled() -> int:
	if not _is_built:
		return _pending_colors.size()
	var i: int = 0
	for item in _fields:
		if _fields[item].button_pressed:
			i += 1
	return i


func get_colors_checked() -> Array[String]:
	var cols: Array[String] = []
	if not _is_built:
		for col: String in COLORS:
			if _pending_colors.has(col):
				cols.append(col)
		return cols
	for col: String in _fields:
		if _fields[col].button_pressed:
			cols.append(col)
	return cols


func uncheck_boxes() -> void:
	_pending_colors.clear()
	if not _is_built:
		return
	for item in _fields:
		_fields[item].set_pressed_no_signal(false)


func set_colors_checked(status: Dictionary) -> void:
	if not _is_built:
		_pending_colors.clear()
		for field in status:
			if typeof(field) == TYPE_STRING and COLORS.has(field) and bool(status[field]):
				_pending_colors[field] = null
		return
	for field in _fields:
		var checked: bool = bool(status.get(field, false))
		_fields[field].set_pressed_no_signal(checked)


func show_box(at_position: Vector2) -> void:
	_build_fields()
	var viewport_rect: Rect2 = get_viewport_rect()
	var max_position: Vector2 = viewport_rect.size - size
	var clamped_position: Vector2 = at_position.clamp(Vector2.ZERO, max_position.max(Vector2.ZERO))
	set_global_position(clamped_position)
	
	if not visible:
		visible = true
		set_process(true)


func hide_box() -> void:
	set_process(false)
	visible = false
