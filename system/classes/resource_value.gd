@tool
extends Resource
class_name ResourceValue

## Use my_resource_filename.changed.connect(function) when more setup is involved instead of linking against more properties and nodes.
## Use my_resource_filename.link(node,property_path) when linking to single property.

enum Sections {
	NONE,
	GENERAL,
	INPUT,
	BEZEL,
	POSTPROCESSING,
	GHOSTING,
	WINDOW,
	PARALLAX,
	IMAGE_VIEWER,
	SHADER,
	}
	
@export var value : Variant :
	set(new_value):
		if value != new_value:
			value = new_value
			#print("ValueEmited")
			changed.emit(value)
			#prints("Using this: ", get_reference_count()) #Debug can tell who is holding it or modifying
	get():
		return value
		
@export_category("ConfigFile Data")
@export var section: Sections = Sections.GENERAL
@export var name: String = ""


func _validate_property(_property: Dictionary) -> void:
	#Autorename from filename for saving in config file
	if name.is_empty() and not resource_path.is_empty():
		var filename = resource_path.get_file().get_basename()
		name = filename.to_snake_case()
		notify_property_list_changed()
		
func link(target_node: Object, property_path: NodePath) -> void:
	target_node.set_indexed(property_path, value) #Sets value immediately
	changed.connect(func(new_value): #Autoconnect signal to a property
		if is_instance_valid(target_node):
			target_node.set_indexed(property_path, new_value)
	)
