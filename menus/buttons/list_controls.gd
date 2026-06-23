extends BoxContainer

signal index_changed

@export var list_ui :Node

@onready var previous: Button = $Previous
@onready var next: Button = $Next
@onready var random: Button = $Random


var list : = []
var index = 0

func _ready() -> void:
	if list_ui:
		list_ui.item_selected.connect(_on_index_changed)
	else:
		assert("No List UI associated with these controls.")
	previous.pressed.connect(_on_previous_pressed)
	next.pressed.connect(_on_next_pressed)
	random.pressed.connect(_on_random_pressed)

func _on_index_changed(new_index):
	index = new_index
	

func list_changed(new_list):
	list = new_list
	index = 0

func _on_previous_pressed():
	index = posmod(index - 1, list.size())
	index_changed.emit(index)
	
func _on_next_pressed():
	index = posmod(index + 1, list.size())
	index_changed.emit(index)
	
func _on_random_pressed():
	#index = list.pick_random() #This returns the element in list not index
	index = randi() % list.size()
	index_changed.emit(index)

func _on_list_item_selected(new_index: int) -> void:
	index = new_index
