extends Node

@export var bloom_intensity: ResourceValue
@export var bloom_toggle: ResourceValue
@export var color_correction_toggle: ResourceValue
@export var bezel_toggle: ResourceValue
@export var transparent_background_toggle: ResourceValue

@export var settings_with_shortcuts : Array[ResourceValue]


#Might overcomplicate things maybe not, possibly fails with Keychain since actions are not registered in InpuptMap
#func _ready() -> void:
	#for setting in settings_with_shortcuts:
		#setting.add_input_action()
#Might overcomplicate things maybe not
#func _unhandled_input(event: InputEvent) -> void:
	#
	#for setting in settings_with_shortcuts:
		#if setting.input_action.is_empty():
			#pass
		#if event.is_action_pressed(setting.input_action, true):
			#setting.action_pressed()
			#get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	#
	if Input.is_action_just_pressed(&"bloom_toogle",true):
		bloom_toggle.value = not bloom_toggle.value
		if bloom_toggle.value:
			Signals.new_notification.emit("Bloom ON")
			Signals.crt_notification.emit("BLOOM")
		else:
			Signals.new_notification.emit("Bloom OFF")
		Signals.switch_toggle.emit(bloom_toggle.value,ImageViewer.filters.BLOOM) #HACK

	if Input.is_action_just_pressed(&"bezel_toggle",true):
		bezel_toggle.value = not bezel_toggle.value
		if bezel_toggle.value:
			Signals.new_notification.emit("Bezel Overlay ON")
			Signals.crt_notification.emit("BEZEL")
		else:
			Signals.new_notification.emit("Bezel Overlay Disabled")

	if Input.is_action_just_pressed(&"transparent_background_toggle",true):
		System.allow_transparent_bg = not System.allow_transparent_bg
		if System.allow_transparent_bg:
			Signals.new_notification.emit("Transparent Background ON")
			Signals.crt_notification.emit("TRANS BG")
		else:
			Signals.new_notification.emit("Transparent Background Disabled")
