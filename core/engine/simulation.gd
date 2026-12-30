extends RefCounted
class_name Simulation

@export var base_power : float = 4.0

var game_state : GameState
var definitions : Dictionary[StringName, BuildingDef]


func add_building(def: BuildingDef) -> void:
	definitions[def.id] = def
	game_state.levels[def.id] = 0


func has_definition(id: StringName) -> bool:
	return definitions.has(id)


func get_level(id: StringName) -> int:
	return game_state.levels[id]


func get_cost(id: StringName) -> Dictionary[StringName, float]:
	var final_cost : Dictionary[StringName, float] = {}
	
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth := definitions[id].growth
		var level := get_level(id)
		
		final_cost[cost] = base_cost * pow(growth, level)
	
	return final_cost


func can_afford(id: StringName) -> bool:
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth := definitions[id].growth
		var level := get_level(id)
		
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
		var growth := definitions[id].growth
		var level := get_level(id)
		
		var final_cost := base_cost * pow(growth, level)
		
		game_state.resources.remove_resource(cost, final_cost)
	
	game_state.add_job(id, get_upgrade_time(id))
	return true


func get_upgrade_time(id: StringName) -> float:
	var base_time : float = definitions[id].upgrade_time
	var growth := definitions[id].growth
	var level := get_level(id)
	
	return base_time * pow(growth, level)


func tick(seconds: float) -> void:
	var efficiency : float = get_efficiency()
	
	for def in definitions:
		if game_state.has_job(def):
			game_state.tick_job(def, seconds)
			continue
		
		var building := definitions[def]
		
		for prod in definitions[building.id].production:
			var production : float = definitions[building.id].production[prod]
			var level := get_level(building.id)
			
			var output := production * level
			
			if building.power_demand > 0.0:
				output *= efficiency
			
			game_state.resources.add_resource(prod, output * seconds)


func get_power_supply() -> float:
	var total_supply : float = base_power
	for def in definitions:
		if game_state.has_job(def):
			continue
		
		var building := definitions[def]
		total_supply += (building.power_supply * get_level(building.id))
	
	return total_supply
	

func get_power_demand() -> float:
	var total_demand : float = 0.0
	for def in definitions:
		if game_state.has_job(def):
			continue
		
		var building := definitions[def]
		total_demand += (building.power_demand * get_level(building.id))
	
	return total_demand


func get_efficiency() -> float:
	if get_power_demand() <= 0.0:
		return 1.0
	
	return min(1.0, get_power_supply() / get_power_demand())


func has_requirements(id: StringName) -> bool:
	for requirement in definitions[id].upgrade_requirements:
		if not has_definition(requirement):
			print("Upgrade requirement is not found")
			return false
		
		if not game_state.get_level(requirement) > 0:
			print("Upgrade requirement is not built")
			return false
		
		if game_state.get_level(requirement) < definitions[id].upgrade_requirements[requirement]:
			print("Upgrade requirement does not meet the level needed")
			return false
	
	return true


func is_busy(id: StringName) -> bool:
	var definition := definitions[id]
	var category := definition.upgrade_type
	
	for def in definitions:
		if def == id:
			continue
		
		var other_definition := definitions[def]
		var other_category := other_definition.upgrade_type
		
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
