extends SubViewportContainer

@onready var preview: TextureRect = %Preview
@onready var border_rect: ReferenceRect = $MinimapBorder
@onready var minimap_camera_border: ReferenceRect = %MinimapCameraBorder

func _ready() -> void:
	#Signals.open_request.connect(set_texture)
	Signals.displaying_new_image.connect(set_texture)
	Signals.window_resized.connect(update_camera_border)
	border_rect.size = size
	update_camera_border()
	#minimap_camera_border.size = Vector2(96,96)
	queue_redraw()

func set_texture(new_texture):
	#preview.texture = get_viewport().get_texture()
	preview.texture = new_texture


func update_camera_border():
	minimap_camera_border.size = get_window().size/10 #FIXME Needs to be dynamic
	
	minimap_camera_border.pivot_offset = get_window().size *.5
	
#func _process(delta: float) -> void:
	##preview.texture = get_viewport().get_texture()
	#preview.texture = get_viewport().get_texture()

func _draw() -> void:
	draw_rect(get_rect().grow(8),Color.WHITE,false,4)
