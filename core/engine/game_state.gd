extends RefCounted
class_name GameState

@export_category("Setting")
@export var major_theme : StringName
@export var minor_theme : StringName
@export var playstyle : StringName
@export_category("Resources")
@export var population : int = 1
@export var resources : Resources = Resources.new()
@export_category("Definitions")
@export var levels : Dictionary[StringName, int]
@export var jobs : Dictionary[StringName, float]


func get_level(id: StringName) -> int:
	return levels[id]


func level_up(id: StringName) -> void:
	levels[id] += 1


func add_job(id: StringName, seconds_remaining: float) -> void:
	jobs[id] = seconds_remaining


func remove_job(id: StringName) -> void:
	jobs.erase(id)


func has_job(id: StringName) -> bool:
	return jobs.has(id)


func get_job(id: StringName) -> float:
	return jobs.get(id, 0.0)


func tick_job(id: StringName, seconds: float) -> void:
	jobs[id] -= seconds
	
	if jobs[id] <= 0.0:
		remove_job(id)
		level_up(id)
