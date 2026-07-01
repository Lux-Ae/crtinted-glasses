extends Label

@export var index: ResourceValue
@export var channel_toggle: ResourceValue

@onready var hide_timer: Timer = $Timer
@export var hide_time = 2.5

func _ready() -> void:
	channel_toggle.link(self,"visible")
	Signals.crt_notification.connect(update_text)
	hide_timer.start(hide_time)
	index.changed.connect(update_channel)
	hide_timer.timeout.connect(hide_channel)

func update_text(new_text :String):
	if channel_toggle.value:
		text = "%s" % (new_text)
		if text.length() > 8:
			text = text.substr(0,8)
		var tween = create_tween()
		tween.tween_property(self,"self_modulate:a",1.0,0.1).from(0)
		hide_timer.start(hide_time)
	
	
func update_channel(channel):
	if channel_toggle.value:
		visible = true
		text = "%d" % (channel + 1)
		var tween = create_tween()
		tween.tween_property(self,"self_modulate:a",1.0,0.1).from(0)
		hide_timer.start(hide_time)
		#tween.tween_property(self,"self_modulate:a",1.0,0.1)

func hide_channel():
	var tween = create_tween()
	tween.tween_property(self,"self_modulate:a",0.0,0.1).from_current()

	
