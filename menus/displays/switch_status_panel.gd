extends HBoxContainer

@export var switch_panel_toggle: ResourceValue


func _ready() -> void:
	switch_panel_toggle.link(self,"visible")
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
