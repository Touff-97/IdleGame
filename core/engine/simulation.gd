extends RefCounted
class_name Simulation

@export var base_power : float = 4.0
@export var click_power : float = 0.5

var game_state : GameState
var definitions : Dictionary[StringName, Def]


#region Definitions
func has_definition(id: StringName) -> bool:
	return definitions.has(id)


func add_building(def: BuildingDef) -> void:
	definitions[def.id] = def
	game_state.levels[def.id] = 0


func get_building_level(id: StringName) -> int:
	return game_state.building_levels[id]


func add_advancement(def: AdvancementDef) -> void:
	definitions[def.id] = def
	#game_state.levels[def.id] = 0


func get_advancement_level(id: StringName) -> int:
	return game_state.advancement_levels[id]
#endregion


#region BuildingDef
func get_cost(id: StringName) -> Dictionary[StringName, float]:
	var final_cost : Dictionary[StringName, float] = {}
	
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth : float = definitions[id].growth
		var level := get_building_level(id)
		
		final_cost[cost] = base_cost * pow(growth, level)
	
	return final_cost


func get_upgrade_time(id: StringName) -> float:
	var base_time : float = definitions[id].upgrade_time
	var growth : float = definitions[id].growth
	var level := get_building_level(id)
	
	var modifier : float = get_modifier("build_time", id)
	return (base_time * pow(growth, level)) * modifier


func get_power_supply() -> float:
	var total_supply : float = base_power
	for def in definitions:
		if not definitions[def] is BuildingDef or game_state.has_job(def):
			continue
		
		var building := definitions[def]
		total_supply += (building.power_supply * get_building_level(building.id))
	
	return total_supply


func get_power_demand() -> float:
	var total_demand : float = 0.0
	for def in definitions:
		if not definitions[def] is BuildingDef or game_state.has_job(def):
			continue
		
		var building := definitions[def]
		total_demand += (building.power_demand * get_building_level(building.id))
	
	return total_demand


func get_efficiency() -> float:
	if get_power_demand() <= 0.0:
		return 1.0
	
	return min(1.0, get_power_supply() / get_power_demand())


func can_afford(id: StringName) -> bool:
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth : float = definitions[id].growth
		var level := get_building_level(id)
		
		var final_cost := base_cost * pow(growth, level)
		
		if game_state.resources.get_resource(cost) < final_cost:
			return false
		
	return true


func buy(id: StringName) -> bool:
	if not can_afford(id):
		print("Not enough resources.")
		return false
	
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth : float = definitions[id].growth
		var level := get_building_level(id)
		
		var final_cost := base_cost * pow(growth, level)
		
		game_state.resources.remove_resource(cost, final_cost)
	
	game_state.add_job(id, get_upgrade_time(id))
	return true
#endregion


#region AdvancementDef
func get_modifier(stat: String, id: StringName) -> float:
	var total_modifier : float = 1.0
	for advancement_id in game_state.chosen:
		var advancement : AdvancementDef = definitions[advancement_id]
		if advancement.stat == stat and ((not advancement.target.is_empty() and advancement.target == id) or advancement.target.is_empty()):
			total_modifier *= (1.0 + advancement.bonus_per_level) * get_advancement_level(advancement_id)
	
	return total_modifier


func has_pending_choice() -> bool:
	var total_building_levels : int = 0
	
	for building_id in game_state.levels:
		if has_definition(building_id) and definitions[building_id] is BuildingDef:
			total_building_levels += game_state.levels[building_id]
	
	if game_state.milestones.slice(game_state.picks_made).has(total_building_levels):
		return true
	
	return false


func get_offer() -> Array[StringName]:
	if not game_state.offered.is_empty():
		return game_state.get_offered_advancements()
	
	var advancements : Array[StringName] = []
	if game_state.has_advancement_slots():
		for advancement_id in definitions:
			var advancement = definitions[advancement_id]
			if advancement is AdvancementDef:
				advancements.append(advancement_id)
	else:
		advancements = game_state.get_advancements()
	
	advancements.shuffle()
	advancements.shuffle()
	advancements.shuffle()
	advancements.resize(3)
	
	game_state.hold_advancements(advancements)
	
	return advancements


func choose(id: StringName) -> void:
	game_state.choose_advancement(id)
#endregion


#region UpgradeTile
func tick(seconds: float) -> void:
	var efficiency : float = get_efficiency()
	
	for def in definitions:
		if not definitions[def] is BuildingDef:
			continue
		
		if game_state.has_job(def):
			game_state.tick_job(def, seconds)
			continue
		
		var building := definitions[def]
		
		for prod in definitions[building.id].production:
			var production : float = definitions[building.id].production[prod]
			var level := get_building_level(building.id)
			
			var output := production * level
			
			if building.power_demand > 0.0:
				output *= efficiency
			
			var modifier : float = get_modifier("production", building.id)
			game_state.resources.add_resource(prod, output * seconds * modifier)


func has_requirements(id: StringName) -> bool:
	for requirement in definitions[id].upgrade_requirements:
		if not has_definition(requirement):
			print("Upgrade requirement is not found")
			return false
		
		if not game_state.get_building_level(requirement) > 0:
			print("Upgrade requirement is not built")
			return false
		
		if game_state.get_building_level(requirement) < definitions[id].upgrade_requirements[requirement]:
			print("Upgrade requirement does not meet the level needed")
			return false
	
	return true


func is_busy(id: StringName) -> bool:
	var definition := definitions[id]
	var category : StringName = definition.upgrade_type
	
	for def in definitions:
		if def == id:
			continue
		
		var other_definition := definitions[def]
		if not other_definition is BuildingDef:
			continue
		
		var other_category : StringName = other_definition.upgrade_type
		
		if category == other_category and game_state.has_job(def):
			return true
	
	return false


func get_status(id: StringName) -> int:
	if not has_definition(id): # Not registered or unlocked
		return 1
	
	if not has_requirements(id): # Doesn't meet the requirements
		return 2
	
	if game_state.has_job(id): # Being constructed, unavailable
		return 3
	
	if is_busy(id): # Another building of its type has a job
		return 4
	
	if not can_afford(id): # Can't afford to upgrade
		return 5
	
	return 0 # Available


func boost(id: StringName) -> void:
	if not game_state.has_job(id):
		return
	
	var modifier : float = get_modifier("click_power", id)
	game_state.tick_job(id, click_power * modifier)
#endregion
