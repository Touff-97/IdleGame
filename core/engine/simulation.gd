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


func buy(id: StringName) -> void:
	if not can_afford(id):
		print("Not enough resources.")
		return
	
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth := definitions[id].growth
		var level := get_level(id)
		
		var final_cost := base_cost * pow(growth, level)
		
		game_state.resources.remove_resource(cost, final_cost)
	
	game_state.levels[id] += 1


func get_upgrade_time(id: StringName) -> float:
	var base_time : float = definitions[id].upgrade_time
	var growth := definitions[id].growth
	var level := get_level(id)
	
	return base_time * pow(growth, level)


func tick(seconds: float) -> void:
	var efficiency : float = get_efficiency()
	
	for def in definitions:
		var building := definitions[def]
		
		for prod in definitions[building.id].production:
			var production : float = definitions[building.id].production[prod]
			var level := get_level(building.id)
			
			var output := production * level
			
			if building.power_demand > 0.0:
				output *= efficiency
			
			game_state.resources.add_resource(prod, output * seconds)


func tick_building(building: BuildingDef, seconds: float) -> void:
	var efficiency : float = get_efficiency()
	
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
		var building := definitions[def]
		total_supply += (building.power_supply * get_level(building.id))
	
	return total_supply
	

func get_power_demand() -> float:
	var total_demand : float = 0.0
	for def in definitions:
		var building := definitions[def]
		total_demand += (building.power_demand * get_level(building.id))
	
	return total_demand


func get_efficiency() -> float:
	if get_power_demand() <= 0.0:
		return 1.0
	
	return min(1.0, get_power_supply() / get_power_demand())
