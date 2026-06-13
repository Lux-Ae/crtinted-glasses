extends FoldableContainer


var camera_feed: CameraFeed
var camera_texture: CameraTexture = CameraTexture.new()
enum yuyv_modes {RGB, SEPARATE, GRAYSCALE, COPY}

@onready var stream_quality: Label = %StreamQuality

@onready var camera_preview: TextureRect = $VBoxContainer/Preview/CameraPreview
@onready var video_stream_check_button: CheckButton = $VBoxContainer/HBoxContainer2/VideoStreamCheckButton


func _ready() -> void:
	if OS.has_feature("windows"):
		print("Camera capture feature not available on Windows")
		queue_free()

	update_cameras()
	CameraServer.connect("camera_feed_added", self.camera_feed_added)
	CameraServer.connect("camera_feed_removed", self.camera_feed_removed)
	video_stream_check_button.toggled.connect(on_video_stream_enabled)
	camera_preview.texture = camera_texture
	

func update_cameras() -> void:
	disable_stream()
	for index in range(0, CameraServer.get_feed_count()):
		camera_feed = CameraServer.get_feed(index)
		if camera_feed.get_name() == "OBS Virtual Camera":
			enable_stream()
		else:
			disable_stream()

func disable_stream():
	if camera_feed:
		camera_feed.set_active(false)
		camera_feed = null
	stream_quality.text = "OBS Stream not found"
	video_stream_check_button.disabled = true
	video_stream_check_button.button_pressed = false

func enable_stream() -> void:
	camera_texture.set_camera_feed_id(camera_feed.get_id())
	var feed_index := 0
	for d in camera_feed.get_formats():
		var fps = str(d["frame_denominator"]) if d["frame_numerator"] == 1 else str(d["frame_denominator"], "/", d["frame_numerator"])
		if d["frame_numerator"] < 0:
			fps = "??"
		stream_quality.text = ("Stream found:\n%s %dx%d@%sfps" % [ d["format"], d["width"], d["height"], fps])
		feed_index += 1
	video_stream_check_button.disabled = true
	#print(camera_feed.get_formats())
	var parameters := {}
	camera_feed.set_format(0, parameters)
	camera_feed.set_active(true)
	video_stream_check_button.disabled = false

	
func on_video_stream_enabled(toggle: bool) -> void:
	if camera_feed:
		#CameraFeed format needs to be set before activating
		camera_feed.set_active(toggle)
		Signals.camera_feed_enabled.emit(camera_texture)
		if not toggle:
			video_stream_check_button.button_pressed = false

func camera_feed_added(_id: int):
	update_cameras.call_deferred()

func camera_feed_removed(_id: int):
	update_cameras.call_deferred()
