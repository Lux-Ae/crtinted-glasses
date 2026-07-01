extends Label

@export var notifications_toggle: ResourceValue

var anim : Tween
var time = 1
func _ready() -> void:
	notifications_toggle.link(self,"visible")
	Signals.new_notification.connect(new_notification_text)
	
func new_notification_text(msg):
	text = msg
	fade_alpha()
	
func fade_alpha():
	if anim:
		anim.kill()
	anim = create_tween()
	anim.tween_property(self,"self_modulate:a",1,time*.2)
	anim.set_trans(Tween.TRANS_EXPO)
	anim.tween_property(self,"self_modulate:a",0,time*2)
