extends TextureButton

signal texture_imported(texture)

@onready var open_image: FileDialog = $OpenImage
var mouse_hover = false

var image_path :String = ""

func _ready() -> void:
	open_image.file_selected.connect(setup_texture)
	open_image.confirmed.connect(setup_texture)
	mouse_entered.connect(func():mouse_hover=true)
	mouse_exited.connect(func():mouse_hover=false)


func _pressed() -> void:
	open_image.popup_centered()
	
func setup_texture(image_path):
	prints("Import texture: ", image_path)
	texture_normal = System.image_to_texture(image_path)
	if texture_normal:
		texture_imported.emit(texture_normal)
		prints("Texture loaded: ", image_path.get_file())


#func _draw():
	##draw_rect(get_rect().grow(-2),Color.WHITE,false,2)
	#if mouse_hover:
		#draw_rect(get_rect().grow(-2),Color.ORANGE,false,2)
