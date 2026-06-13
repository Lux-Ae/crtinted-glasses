extends Button

signal folder_imported(folder)

@onready var open_folder: FileDialog = $OpenFolder
var mouse_hover = false

var path = ""

func _ready() -> void:
	open_folder.dir_selected.connect(setup_folder)
	open_folder.confirmed.connect(setup_folder)
	mouse_entered.connect(func():mouse_hover=true)
	mouse_exited.connect(func():mouse_hover=false)


func _pressed() -> void:
	open_folder.popup_centered()
	
func setup_folder(folder_path):
	prints("Folder selected: ", folder_path)
	text = folder_path
	path = folder_path
