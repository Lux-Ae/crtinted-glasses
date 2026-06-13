extends FoldableContainer

var radius = 16
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _draw() -> void:
	draw_circle(Vector2(48,radius),15,Color.DARK_GRAY,true,-1,true)
	draw_circle(Vector2(48,radius),11,Color.YELLOW,true,-1,true)
	draw_circle(Vector2(48,radius),5,Color.BLACK,true,-1,true)
	
	draw_circle(Vector2(48*1.8,radius),15,Color.DARK_GRAY,true,-1,true)
	draw_circle(Vector2(48*1.8,radius),11,Color.WHITE,true,-1,true)
	draw_circle(Vector2(48*1.8,radius),5,Color.BLACK,true,-1,true)
	
	draw_circle(Vector2(48*2.6,radius),15,Color.DARK_GRAY,true,-1,true)
	draw_circle(Vector2(48*2.6,radius),11,Color.ORANGE_RED,true,-1,true)
	draw_circle(Vector2(48*2.6,radius),5,Color.BLACK,true,-1,true)
	#for i in ["r","g","b"].size():
		#draw_circle(Vector2(48+i*radius,radius),15,Color.DARK_GRAY,true,-1,true)
		#draw_circle(Vector2(48+i*radius,radius),11,Color(i,i,i),true,-1,true)
		##draw_circle(Vector2(48+i*radius,radius),11,Color.YELLOW,true,-1,true)
		#draw_circle(Vector2(48+i*radius,radius),5,Color.BLACK,true,-1,true)
