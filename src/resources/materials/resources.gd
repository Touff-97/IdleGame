extends Resource
class_name Resources

@export var ore : int = 0
@export var crystal : int = 0
@export var essence : int = 0
@export var energy : int = 0
@export var obscurion : int = 0

signal resources_changed


func set_resource(resource: String, amount: int) -> void:
	set(resource, amount)
	
	resources_changed.emit()


func add_resource(resource: String, amount: int) -> void:
	set(resource, get(resource) + amount)
	
	resources_changed.emit()


func remove_resource(resource: String, amount: int) -> void:
	set(resource, get(resource) - amount)
	
	resources_changed.emit()


func get_resource(resource: String) -> int:
	return get(resource)
