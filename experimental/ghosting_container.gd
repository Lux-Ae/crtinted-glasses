extends SubViewportContainer

#if ghosting container is child of shaded image and image is hidden it stops updating creating a still effect
# Additional control via this node material is not possible, but BURN-IN happens when modulate raw over 1.0 
@onready var viewport: SubViewport = $SubViewport
#const MAX_GHOST_FRAMES = 8
var frame_delay = 0
var ghosting_persistence = 0.4 #1.0 too high/slow,  0.7 too slow but cool effects 0.6 works but dark#Fun stuff 0.1 too low 0.2=toosubtle
var fade_time = 0.16# at 0.40 fade with 0.5 alpha is too dark to see anything, need a better ratio like 1/framerate at 0.4 the image "dies" slowly, cool effect
var frame_count = 0
#var frameskip_enabled = true
var frame_skip = 2

const NAIVE_BEAM = preload("uid://sgre3verr2ag")

const CRT_SIMULATION= preload("uid://c28ht7841f40c")



var ghost_shader
#Testing
#Ghost peristence 0.2 fade 0.4 is very dark and slow
func _ready() -> void:
	ghost_shader = ShaderMaterial.new()
	ghost_shader.shader = NAIVE_BEAM
	
func update_ghosting():
	if frame_skip: #DANGER Dangerous pulsating light
		frame_count += 1
		#printt("frame",frame_count)
		frame_count = posmod(frame_count, frame_skip)
		#printt("skipping = 1+",frame_count)
		if not frame_count:
			create_ghost_frame()
	else:
		create_ghost_frame()
	

func create_ghost_frame():
	#if viewport.get_child_count() < MAX_GHOST_FRAMES:
		var img = TextureRect.new()
		img.set_anchors_preset(Control.PRESET_FULL_RECT)
		img.texture = get_viewport().get_texture()
		#img.material = ghost_shader
		#img.texture_repeat = true
		#img.use_parent_material = true
		#ghost_shader.set_shader_parameter("tex",img.texture)
		#img.shader = GAMEBOY_MATRIX
		#for i in frame_delay: #FIXME Should be after last texture created to be effective, or before add child frame
			#await RenderingServer.frame_post_draw
		#img.texture = ImageTexture.create_from_image(DisplayServer.screen_get_image(0)) #TEST Ghosting with screen capture
		#alpha = trail persistance
		img.modulate.a = ghosting_persistence 
		viewport.add_child(img)
		fade_out(img,fade_time)#Frame time should be tweakable 0.166 is good default

func fade_out(node,time = 0.16):
	var t :Tween = create_tween()
	#t.set_ease(Tween.EASE_IN_OUT) #Fun stuff
	t.set_trans(Tween.TRANS_EXPO) #Fun stuff
	t.tween_property(node,"modulate:a",0,time)
	await(t.finished)
	node.queue_free()


#func ghosting_effect_a():
	#await RenderingServer.frame_post_draw
	#ghosting_image.texture = get_viewport().get_texture()
	#ghosting_image.modulate.a = 0.8
	#await RenderingServer.frame_post_draw
	#ghosting_image.modulate.a = 0.5
	#await RenderingServer.frame_post_draw
	#ghosting_image.modulate.a = 0.0


#func ghosting_effect_b():
	#await RenderingServer.frame_post_draw
	#ghosting_image.texture = get_viewport().get_texture()
	#ghosting_image.modulate.a = 0.5
	#await RenderingServer.frame_post_draw
	#ghosting_image.modulate.a = 0.0
