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


func get_cost(id: StringName) -> float:
	var base_cost := definitions[id].base_cost
	var cost_growth := definitions[id].cost_growth
	var level := get_level(id)
	
	return base_cost * pow(cost_growth, level)


func buy(id: StringName) -> void:
	if game_state.ore < get_cost(id):
		print("Not enough resources.")
		return
	
	game_state.ore -= get_cost(id)
	game_state.levels[id] += 1


func tick(seconds: float) -> void:
	var efficiency : float = get_efficiency()
	
	for def in definitions:
		var building := definitions[def]
		var output := building.ore_per_second * get_level(building.id)
		
		if building.power_demand > 0.0:
			output *= efficiency
		
		game_state.ore += output * seconds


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
