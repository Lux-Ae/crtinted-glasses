extends Control

@onready var import_texture_button: TextureButton = %ImportTextureButton
@onready var import_folder_button: Button = %ImportFolderButton
@onready var width_value: SpinBox = %WidthValue
@onready var height_value: SpinBox = %HeightValue

var luts

func _ready() -> void:
	import_texture_button.texture_imported.connect(image_to_3dtexture)
	import_folder_button.folder_imported.connect(folder_to_3dtexture)

func image_to_3dtexture(texture):
	var image = texture.get_image()
	var lut = System.import_3d_texture_from_image(image,8,8)
	
func folder_to_3dtexture(path):
	var list = System.list_dir_images(path)
	print(list)
