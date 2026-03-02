extends FileDialog

func _ready() -> void:
	var valid_filters = []
	for i in System.valid_formats:
		valid_filters.append("*.%s" % i)
	filters = valid_filters
