extends Container

@export var index : ResourceValue
@export var image_list : ResourceValue

@onready var current_image_index: Label = %CurrentImageIndex
@onready var image_count: Label = %ImageCount
@onready var prev_image: Button = %PrevImage
@onready var next_image: Button = %NextImage


func _ready() -> void:
	index.changed.connect(update_image_index)
	image_list.changed.connect(update_image_count)
	prev_image.pressed.connect(on_prev_image)
	next_image.pressed.connect(on_next_image)

func update_image_index(new_index):
	current_image_index.text =  " %d " % (new_index + 1)
	
func update_image_count(images):
	index.value = images.size()
	image_count.text =  " / %s " % str(images.size())

func on_prev_image():
	index.value -= 1
	
func on_next_image():
	index.value += 1
