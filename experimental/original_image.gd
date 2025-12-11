extends TextureRect

var anim :Tween
var time = 3

func _ready() -> void:
	#fade_alpha()
	pass

func fade_alpha():
	anim = create_tween()
	anim.set_loops(0)
	anim.set_trans(Tween.TRANS_QUINT)
	anim.tween_property(self,"self_modulate:a",0,time)
	anim.tween_property(self,"self_modulate:a",1,time)
	
