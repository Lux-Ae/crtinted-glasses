extends SubViewportContainer

@onready var preview: TextureRect = %Preview
@onready var border_rect: ReferenceRect = $MinimapBorder
@onready var minimap_camera_border: ReferenceRect = %MinimapCameraBorder

func _ready() -> void:
	#Signals.open_request.connect(set_texture)
	Signals.displaying_new_image.connect(set_texture)
	border_rect.size = size
	update_camera_border(get_viewport().size / 10)
	#minimap_camera_border.size = Vector2(96,96)
	queue_redraw()

func set_texture(new_texture):
	#preview.texture = get_viewport().get_texture()
	preview.texture = new_texture


func update_camera_border(new_size):
	minimap_camera_border.size = new_size #FIXME Needs to be dynamic
	
#func _process(delta: float) -> void:
	##preview.texture = get_viewport().get_texture()
	#preview.texture = get_viewport().get_texture()

func _draw() -> void:
	draw_rect(get_rect().grow(8),Color.WHITE,false,4)
