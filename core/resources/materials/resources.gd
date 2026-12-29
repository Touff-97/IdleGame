extends Resource
class_name Resources

@export var amounts : Dictionary[StringName, float] = {
	&"ore": 10.0,
	&"crystal": 0.0,
	&"essence": 0.0,
	&"obscurion": 0.0
}

signal resources_changed


func set_resource(resource: StringName, amount: float) -> void:
	amounts[resource] = amount
	
	resources_changed.emit()


func add_resource(resource: StringName, amount: float) -> void:
	amounts[resource] += amount
	
	resources_changed.emit()


func remove_resource(resource: StringName, amount: float) -> void:
	amounts[resource] -= amount
	
	resources_changed.emit()


func get_resource(resource: StringName) -> float:
	return amounts[resource]


func get_resources() -> Dictionary[StringName, float]:
	return amounts
