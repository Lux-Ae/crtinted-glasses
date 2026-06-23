extends MarginContainer


var changelog = "res://CHANGELOG.md"
#@onready var text_file_display: TextEdit = $TextEdit
@onready var text_edit: MarkdownLabel = %TextEdit

func _ready() -> void:
	display_changelog_text(changelog)


func display_changelog_text(file):
	var text_file = FileAccess.open(file,FileAccess.READ)
	var text = text_file.get_as_text()
	#text_file_display.text = text
	text_edit.markdown_text = text
