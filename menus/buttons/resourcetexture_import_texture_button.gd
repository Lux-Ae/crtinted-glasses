extends Button

@export var imported_texture: ResourceTexture
@onready var open_image: FileDialog = $OpenImage

var mouse_hover = false

func _ready() -> void:
	imported_texture.link_texture(self,"icon")
	open_image.file_selected.connect(setup_texture)
	open_image.confirmed.connect(setup_texture)
	mouse_entered.connect(func():mouse_hover=true)
	mouse_exited.connect(func():mouse_hover=false)

func _pressed() -> void:
	open_image.popup_centered()
	
func setup_texture(image_path):
	prints("Selected Image:",image_path)
	var loaded_texture = System.image_to_texture(image_path)
	if loaded_texture:
		imported_texture.texture = loaded_texture
		
#func _draw() -> void:
	#if mouse_hover:
		#draw_rect(get_rect().grow(-2),Color.ORANGE,false,2)
