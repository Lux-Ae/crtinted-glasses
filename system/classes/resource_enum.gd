@tool
extends ResourceValue
class_name SettingEnum

@export var enum_value : TextureRect.StretchMode :
	set(new_value):
		if enum_value != new_value:
			enum_value = new_value
			changed.emit(enum_value)
	get():
		return enum_value
