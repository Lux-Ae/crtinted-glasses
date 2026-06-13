extends VBoxContainer

@onready var screen_area_width: HSlider = $ScreenAreaWidth
@onready var screen_area_height: HSlider = $ScreenAreaHeight

@onready var screen_position_x: HSlider = $ScreenPositionX
@onready var screen_position_y: HSlider = $ScreenPositionY


func _ready() -> void:
	screen_position_x.value_changed.connect(update_screen_area_selection)
	screen_position_y.value_changed.connect(update_screen_area_selection)
	screen_area_width.value_changed.connect(update_screen_area_selection)
	screen_area_height.value_changed.connect(update_screen_area_selection)

func update_screen_area_selection(_value):
	Signals.bezel_screen_area_changed.emit(
		Vector2(screen_position_x.value,screen_position_y.value),
		screen_area_width.value,
		screen_area_height.value,
		)

func _process(delta: float) -> void:
	pass
