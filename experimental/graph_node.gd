extends GraphNode

#TODO

@onready var texture_rect: TextureRect = $TextureRect

var texture :Texture
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Signals.open_request.connect(setup_texture)
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func setup_texture(new_texture):
	texture_rect.texture = System.image_to_texture(new_texture[0])
