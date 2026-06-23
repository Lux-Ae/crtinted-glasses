extends Control

var path = "res://manual"

@onready var topic_list: VBoxContainer = $SplitContainer/ScrollContainer/TopicList
@onready var topic_text: VBoxContainer = $SplitContainer/ScrollContainer2/TopicText
#@onready var text_file_display: TextEdit = $SplitContainer/ScrollContainer2/TopicText/TextFileDisplay
@onready var text_file_display: MarkdownLabel = $SplitContainer/ScrollContainer2/TopicText/MarkdownLabel

func _ready() -> void:
	list_help_topics(path)
	topic_list.queue_sort()


func list_help_topics(path):
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				pass
			else:
				if file_name.ends_with("txt"):
					var topic = Button.new()
					topic.alignment =HORIZONTAL_ALIGNMENT_LEFT
					topic.text = file_name.get_basename()
					topic_list.add_child(topic)
					topic.pressed.connect(display_manual_text.bind(path+"/"+file_name))

			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")
		
func display_manual_text(file):
	var text_file = FileAccess.open(file,FileAccess.READ)
	var text = text_file.get_as_text()
	#text_file_display.text = text
	text_file_display.markdown_text = text
	
