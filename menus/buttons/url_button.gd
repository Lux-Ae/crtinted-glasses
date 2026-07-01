extends LinkButton

@export var thanks: Label

func _pressed() -> void:
	thanks.show()
	get_parent().hide()
