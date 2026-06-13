extends HSlider

var images = 1

func _ready() -> void:
	Signals.open_request.connect(update_values)
	Signals.index_changed.connect(update_index)
	value_changed.connect(_on_value_changed)

func update_values(images):
	max_value = images.size()
	value = 0

func update_index(index):
	set_value_no_signal(index)

func _on_value_changed(value: float) -> void:
	Signals.index_changed.emit(int(value-1))
