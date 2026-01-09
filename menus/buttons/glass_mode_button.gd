extends Control

func _ready() -> void:
	#if not OS.has_feature("windows") or not OS.has_feature("macos"):
	if OS.has_feature("linux"):
		#print("Glass Mode not available on Linux")
		queue_free()
