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
@export var building_levels : Dictionary[StringName, int]
@export var jobs : Dictionary[StringName, float]
@export_category("Advancements")
@export var offered : Array[StringName]
@export var advancement_levels : Dictionary[StringName, int]
@export var picks_made : int = 0
@export var max_slots : int = 4
@export var milestones := [3, 7, 12, 25]
@export_category("Synergies")
@export var synergies : Dictionary[StringName, bool]
@export_category("Interaction")
@export var rock_hits : Dictionary[StringName, int]
@export var rock_cooldowns : Dictionary[StringName, float]


#region Buildings
func get_building_level(id: StringName) -> int:
	return building_levels[id]


func level_up_building(id: StringName) -> void:
	building_levels[id] += 1
#endregion


#region Jobs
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
		level_up_building(id)
#endregion


#region Advancements
func get_advancement_level(id: StringName) -> int:
	return advancement_levels[id]


func hold_advancements(advancements: Array[StringName]) -> void:
	offered = advancements


func get_offered_advancements() -> Array[StringName]:
	return offered


func choose_advancement(id: StringName) -> void:
	if not advancement_levels.has(id):
		advancement_levels[id] = 0
	
	advancement_levels[id] += 1
	picks_made += 1
	offered.clear()


func get_advancements() -> Array[StringName]:
	return advancement_levels.keys()


func has_advancement_slots() -> bool:
	return get_advancements().size() < max_slots
#endregion


#region Synergies
func get_synergies() -> Array[StringName]:
	return synergies.keys()
#endregion


#region Interactions
func get_rock_hits(id: StringName) -> int:
	return rock_hits[id]


func set_rock_hits(id: StringName, amount: int) -> void:
	rock_hits[id] = amount


func add_rock_hit(id: StringName) -> void:
	rock_hits[id] += 1


func get_rock_cooldown(id: StringName) -> float:
	return rock_cooldowns[id]


func set_rock_cooldown(id: , amount: float) -> void:
	rock_cooldowns[id] = amount


func remove_rock_cooldown(id: StringName) -> void:
	rock_cooldowns.erase(id)


func process_hit(id: StringName) -> void:
	if get_rock_hits(id) >= 5:
		set_rock_hits(id, 0)
		set_rock_cooldown(id, 20.0)
		return
	
	add_rock_hit(id)


func has_rock_cooldown(id: StringName) -> bool:
	return rock_cooldowns.has(id)


func tick_rock_cooldown(id: StringName, seconds: float) -> void:
	rock_cooldowns[id] -= seconds
	
	if rock_cooldowns[id] <= 0.0:
		remove_rock_cooldown(id)
#endregion
