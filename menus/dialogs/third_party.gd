extends Control

var path = "res://thirdparty"
@onready var project_list: VBoxContainer = $SplitContainer/ScrollContainer/ProjectList
@onready var project_text: VBoxContainer = $SplitContainer/ScrollContainer2/ProjectText
@onready var text_file_display: TextEdit = $SplitContainer/ScrollContainer2/ProjectText/TextFileDisplay

var licenses = []

func _ready() -> void:
	list_projects(path)
	populate_list(licenses)
	project_list.queue_sort()
	pass
	
func list_projects(path):
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				pass
			else:
				if file_name.ends_with("txt"):
					licenses.append(file_name)
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")

func populate_list(list):
	for i in list:
		var button = Button.new()
		button.text = i.get_basename()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		project_list.add_child(button)
		button.pressed.connect(display_license_text.bind(path+"/"+i))

func display_license_text(file):
	var text_file = FileAccess.open(file,FileAccess.READ)
	var text = text_file.get_as_text()
	text_file_display.text = text
