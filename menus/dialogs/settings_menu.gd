extends AcceptDialog

@onready var settings_list: ItemList = %SettingsList
@onready var options_list: VBoxContainer = %OptionsList
@onready var settings_tree: Tree = %SettingsTree

enum SETTINGS {
	Appearance,
	#Window,
	Folders,
	Hotkeys,
	}

var todo_settings = [
	"STARTUP remember last shader used",
	"remeber folder opened",
]

var settings = {
	"Appearance" :[],
	"Window":[],
	"Folders":[],
	"Hotkeys":[],
	}

var top_level_settings = {
	"Appearance" :1,
	"Window":[2,22,222],
	"Folders":"3 Just String",
	"Hotkeys":[4,"and string"],
	"Test":{"nested1":["nestedvalue"]},
	"Test2":{"nestedkey":{"nestedvalue":"nestedvalue2"}}
	}


const hotkeys_section = preload("uid://bq7ibhm0txl5p")

func _ready() -> void:
	Signals.show_settings.connect(popup_centered)
	settings_list.item_selected.connect(populate_settings_panel)
	populate_settings_panel(hotkeys_section)
	
func populate_settings_panel(section):
	#print(top_level_settings.values())
	System.get_dictionary_values_recursive(top_level_settings)
	var root = settings_tree.create_item()
	settings_tree.hide_root = true
	#root.set_text(0,"TOP")
	#TODO Make this recursive, single pass on dicitonary and builds everything
	for i in top_level_settings:
		var child1 = settings_tree.create_item(root)
		child1.set_text(0,i)
		var subchild1 = settings_tree.create_item(child1)
		subchild1.set_text(0, "Subchild1")
		
		var child2 = settings_tree.create_item(root)
		child2.set_text(0,"Other Listing")
		

	for i in options_list.get_children():
		i.queue_free()
	match section:
		SETTINGS.Appearance:
			pass
		SETTINGS.Folders:
			pass
		SETTINGS.Hotkeys:
			var instance = hotkeys_section.instantiate()
			options_list.add_child(instance)
	#for i in settings:
		#settings_list.add_item(i)
	pass
	
func show_options(category):
	pass

func _process(delta: float) -> void:
	pass

func hide_notifications():#TODO
	var always
	var show_when_ui_hidden
