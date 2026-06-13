extends Container


@onready var current_image_index: Label = %CurrentImageIndex
@onready var image_count: Label = %ImageCount
@onready var prev_image: Button = %PrevImage
@onready var next_image: Button = %NextImage

var index = 1

func _ready() -> void:
	Signals.open_request.connect(update_image_count)
	Signals.index_changed.connect(update_image_index)

func update_image_index(index):
	current_image_index.text =  " %s " % (index + 1)
	
func update_image_count(images):
	index = images.size()
	image_count.text =  " / %s " % str(images.size())

func on_prev_image():
	index -= 1
	Signals.index_changed.emit(index)
	
func on_next_image():
	index += 1
	Signals.index_changed.emit(index)
	
	
