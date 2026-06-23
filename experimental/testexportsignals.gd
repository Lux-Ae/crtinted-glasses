extends Button

#Does not work as expected
signal MySignal

@export var assigned_signal :Signal = Signals.image_scale_changed

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _pressed() -> void:
	print(assigned_signal)
