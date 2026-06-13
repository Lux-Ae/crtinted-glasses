# my_item_template.gd
extends Button # Change this to your preferend control type.

@export var thumbnail_size = 128

# Store the original data and index for later use
var item_data
var item_index: int = -1

@onready var button: Button = $Button
@onready var image: TextureRect = $Image


func _ready():
	assert(button != null, "Assign the button in the  `item_template.tscn` for this example.")
	focus_mode = Control.FOCUS_ALL
	# EXAMPLE: Access data
	button.button_down.connect(_on_button_down)
	
	custom_minimum_size = Vector2.ONE * thumbnail_size

# EXAMPLE: Access data
func _on_button_down():
	# Print both the displayed text and original data
	#print("Button clicked - Index: ", item_index, " Data: ", item_data, " Text: ", button.text)
	print("Index: ", item_index, " Data: ", item_data)

# This is called by LazyListBox: to configure the item
func configure_item(index: int, data):
	item_index = index
	item_data = data
	#button.text = str(data)  # Display the data as button text
	image.texture = System.image_to_texture(data)
