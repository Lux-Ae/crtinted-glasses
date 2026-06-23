extends Node

@export var lazy_list: LazyListBox

func _ready():
	Signals.open_request.connect(populate_data.bind())
	assert(lazy_list != null, "Assign the lazy_list control! It's usually the lazy_list_box.tscn you dropped in your scene.")
	#dummy_data()
	
# Create simple test data with 500 items
func dummy_data():
	var test_data = []
	for i in range(50):
		test_data.append("Item " + str(i))
	# Set the data
	lazy_list.set_data(test_data)

func populate_data(list_data):
	lazy_list.set_data(list_data)
