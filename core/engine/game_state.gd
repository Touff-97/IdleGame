extends RefCounted
class_name GameState

@export var population : int = 1
@export var resources : Resources = Resources.new()
@export var levels : Dictionary[StringName, int]


func get_level(id: StringName) -> int:
	return levels[id]
