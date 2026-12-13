extends PanelContainer


signal window_closed


const ADD_STR: String = "[font_size=20][b][color=SKY_BLUE]New[/color][/b][/font_size]\n[ul]%s[/ul]\n"
const FIX_STR: String = "[font_size=20][b][color=SKY_BLUE]Fixes[/color][/b][/font_size]\n[ul]%s[/ul]"

@onready var close_button: Button = $MainCenter/MainPanel/MainContainer/TitlePanel/TitleContainer/CloseButton
@onready var changes_rt_label: RichTextLabel = $MainCenter/MainPanel/MainContainer/InfoContainer/ChangesRTLabel


const adds: Array[String] = [
	"Added GIF support for splash screen. ᓚᘏᕐᐷ",
	"Improved how tags are handled internally. Improving startup load speed on large databases ʕ•ᴥ•ʔ",
	"Added a new wizard setting option that'll let you customize character properties",
	"Added a new wizard setting option that'll let you customize clothing entries",
	"Added a skip button on the new alt creation screen in case you only need one extra list",
	"Added a small feedback on using shortcuts to control the tagger (Alt+c, Ctrl+i, etc.)"
]

const fixes: Array[String] = [
	"Fixed tag priority not being truly removed when deleted",
	"Fixed custom sorting not working for non-registered tags",
	"Fixed adding tags via text not respecting aliasing rules",
	"Fixed the tag list not scrolling to the bottom when submitting new tags",
	"Fixed apparel items not saving when working on wizard characters",
	"Fixed GUI not responding after exporting tags to file",
	"Fixed category icon not applying correctly to alt lists of a current project when just registering a tag",
	"Fixed opening a project while current is unsaved causing an error",
	"Fixed loading a template not adding suggestions for the tags",
	"Fixed suggestions of each alt not saving properly",
	"Fixed cancelling the save when opening a new tag list triggering the project list anyways.",
	"Fixed custom sorting not reopening after the first time and blocking input.",
	"Fixed alt lists not being removed from the menu on new list",
	"Fixed 'Save As' not creating a different save of a project.",
	"Fixed wiki thumbnail images not working correctly.",
	"Fixed erasing tags not working correctly.",
	"Fixed changing lists after deleting a tag causing a crash",
	"Corrected the page count on the tags window showing a float instead of an integer",
	"Fixed prefixes not working correctly.",
	"Fixed wizard image viewer zoom/drag not working."]


func _ready() -> void:
	var news_str: String = ""
	if not adds.is_empty():
		var news: PackedStringArray = []
		for item in adds:
			news.append(" " + item)
		news_str = ADD_STR % "\n".join(news)
	
	if not fixes.is_empty():
		var news: PackedStringArray = []
		for item in fixes:
			news.append(" " + item)
		news_str += FIX_STR % "\n".join(news)
	
	changes_rt_label.text = news_str
	close_button.pressed.connect(_on_ok_pressed)


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed(&"ui_cancel"):
		_on_ok_pressed()
		get_viewport().set_input_as_handled()


func _on_ok_pressed() -> void:
	SingletonManager.TagIt.settings.news_shown = DataManager.TAGIT_VERSION_ARRAY
	window_closed.emit()
	queue_free()
