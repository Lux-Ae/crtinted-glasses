extends FoldableContainer

@onready var camera_list: ItemList = %CameraList
@onready var feed_list: ItemList = %FeedList
@onready var formats: OptionButton = %FormatOptionButton
@onready var enable_video_stream: CheckButton = %VideoStreamCheckButton
@onready var refresh_button: Button = $VBoxContainer/Cameras/RefreshButton

var selected_camera_feed: CameraFeed
var camera_texture: CameraTexture = CameraTexture.new()
enum yuyv_modes {RGB, SEPARATE, GRAYSCALE, COPY}


#@onready var camera_preview: TextureRect = %CameraPreview


func _ready() -> void:
	if OS.has_feature("windows"):
		print("Camera capture feature not available on Windows")
		queue_free()

	update_cameras()
	CameraServer.connect("camera_feed_added", self.camera_feed_added)
	CameraServer.connect("camera_feed_removed", self.camera_feed_removed)
	camera_list.item_selected.connect(on_camera_selected)
	feed_list.item_selected.connect(on_feed_selected)
	enable_video_stream.toggled.connect(on_video_stream_enabled)
	formats.pressed.connect(on_yuyv_mode_changed)
	#camera_preview.texture = camera_texture
	
	refresh_button.pressed.connect(update_cameras)
	
func update_cameras() -> void:
	disable_camera_feed()
	camera_list.clear()
	feed_list.clear()
	for index in range(0, CameraServer.get_feed_count()):
		var camera_feed := CameraServer.get_feed(index)
		camera_list.add_item(camera_feed.get_name())

func on_video_stream_enabled(toggle: bool) -> void:
	if selected_camera_feed:
		#CameraFeed format needs to be set before activating
		selected_camera_feed.set_active(toggle)
		Signals.camera_feed_enabled.emit(camera_texture)
		if not toggle:
			disable_camera_feed()


func on_camera_selected(index: int) -> void:
	disable_camera_feed()
	if selected_camera_feed:
		enable_video_stream.set_pressed_no_signal(false)
	selected_camera_feed = CameraServer.get_feed(index)
	camera_texture.set_camera_feed_id(selected_camera_feed.get_id())
	update_feeds()


func update_feeds() -> void:
	feed_list.clear()
	var feed_index := 0
	for d in selected_camera_feed.get_formats():
		var fps = str(d["frame_denominator"]) if d["frame_numerator"] == 1 else str(d["frame_denominator"], "/", d["frame_numerator"])
		if d["frame_numerator"] < 0:
			fps = "??"
		feed_list.add_item("%d: %s %dx%d@%sfps" % [feed_index, d["format"], d["width"], d["height"], fps])
		feed_index += 1
	enable_video_stream.disabled = true


func on_feed_selected(index: int) -> void: #TODO Is it working?
	disable_camera_feed()
	var parameters := {}
	match index:
		#yuyv_modes.RGB:
			#parameters = {"output": "rgb"} 
		yuyv_modes.SEPARATE:
			parameters = {"output": "separate"} 
		yuyv_modes.GRAYSCALE:
			parameters = {"output": "grayscale"} 
		yuyv_modes.COPY:
			parameters = {"output": "copy"} 
	if selected_camera_feed:
		selected_camera_feed.set_format(index, parameters)
	enable_video_stream.disabled = false



func on_yuyv_mode_changed() -> void: #TODO Is it working?
	if feed_list.get_child_count() > 0:
		on_feed_selected(feed_list.get_selected_items()[0])

func camera_feed_added(_id: int):
	update_cameras.call_deferred()

func camera_feed_removed(_id: int):
	update_cameras.call_deferred()

func disable_camera_feed():
	enable_video_stream.button_pressed = false
	
