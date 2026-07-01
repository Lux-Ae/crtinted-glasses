extends Button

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
	icon = System.image_to_texture(image_path)
	if icon:
		texture_imported.emit(icon)
		prints("Texture loaded: ", image_path.get_file())

#func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	#return data is Texture
	#
#func _drop_data(at_position: Vector2, data: Variant) -> void:
	#var icon = data
#
#func _get_drag_data(at_position: Vector2) -> Texture:
	##var mydata = make_data() 
	#var drag_preview = TextureRect.new()
	#drag_preview.custom_minimum_size = Vector2(64,64)
	#drag_preview.expand_mode =TextureRect.EXPAND_IGNORE_SIZE
	#drag_preview.stretch_mode =TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	#set_drag_preview(drag_preview)
	#if icon:
		#drag_preview.texture = icon
		#return icon
	#else:
		#drag_preview.texture = System.PLACEHOLDER
		#return System.PLACEHOLDER
	

#func _draw():
	##draw_rect(get_rect().grow(-2),Color.WHITE,false,2)
	#if mouse_hover:
		#draw_rect(get_rect().grow(-2),Color.ORANGE,false,2)
