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
	game_state.building_levels[def.id] = 0


func add_advancement(def: AdvancementDef) -> void:
	definitions[def.id] = def


func add_synergy(def: SynergyDef) -> void:
	definitions[def.id] = def
#endregion


#region BuildingDef
func get_cost(id: StringName) -> Dictionary[StringName, float]:
	var final_cost : Dictionary[StringName, float] = {}
	
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth : float = definitions[id].growth
		var level := game_state.get_building_level(id)
		
		final_cost[cost] = base_cost * pow(growth, level)
	
	return final_cost


func get_upgrade_time(id: StringName) -> float:
	var base_time : float = definitions[id].upgrade_time
	var growth : float = definitions[id].growth
	var level := game_state.get_building_level(id)
	
	var modifier : float = get_modifier("build_time", id)
	return (base_time * pow(growth, level)) / modifier


func get_production_rate(id: StringName, resource: StringName) -> float:
	var efficiency : float = get_efficiency()
	var production : float = definitions[id].production[resource]
	var level := game_state.get_building_level(id)
	
	var output := production * level
	
	if definitions[id].power_demand > 0.0:
		output *= efficiency
	
	var modifier : float = get_modifier("production", id)
	return output * modifier


func get_power_supply() -> float:
	var total_supply : float = base_power
	for def in definitions:
		if not definitions[def] is BuildingDef or game_state.has_job(def):
			continue
		
		var building := definitions[def]
		total_supply += (building.power_supply * game_state.get_building_level(building.id))
	
	return total_supply


func get_power_demand() -> float:
	var total_demand : float = 0.0
	for def in definitions:
		if not definitions[def] is BuildingDef or game_state.has_job(def):
			continue
		
		var building := definitions[def]
		total_demand += (building.power_demand * game_state.get_building_level(building.id))
	
	return total_demand


func get_efficiency() -> float:
	if get_power_demand() <= 0.0:
		return 1.0
	
	return min(1.0, get_power_supply() / get_power_demand())


func can_afford(id: StringName) -> bool:
	for cost in definitions[id].base_cost:
		var base_cost : float = definitions[id].base_cost[cost]
		var growth : float = definitions[id].growth
		var level := game_state.get_building_level(id)
		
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
		var level := game_state.get_building_level(id)
		
		var final_cost := base_cost * pow(growth, level)
		
		game_state.resources.remove_resource(cost, final_cost)
	
	game_state.add_job(id, get_upgrade_time(id))
	return true
#endregion


#region AdvancementDef
func get_modifier(stat: String, id: StringName) -> float:
	var total_modifier : float = 1.0
	for advancement_id in game_state.get_advancements():
		var advancement : AdvancementDef = definitions[advancement_id]
		if advancement.stat == stat and ((not advancement.target.is_empty() and advancement.target == id) or advancement.target.is_empty()):
			total_modifier *= 1.0 + (advancement.bonus_per_level * game_state.get_advancement_level(advancement_id))
	
	for synergy_id in definitions:
		var synergy = definitions[synergy_id]
		if not synergy is SynergyDef or not meets(synergy, game_state.advancement_levels):
			continue
		
		if synergy.stat == stat and ((not synergy.target.is_empty() and synergy.target == id) or synergy.target.is_empty()):
			total_modifier *= 1.0 + definitions[synergy_id].bonus
	
	return total_modifier


func has_pending_choice() -> bool:
	var total_building_levels : int = 0
	
	for building_id in definitions:
		if has_definition(building_id) and definitions[building_id] is BuildingDef:
			total_building_levels += game_state.get_building_level(building_id)
	
	print(game_state.get_advancement_milestone())
	if total_building_levels >= game_state.get_advancement_milestone():
		game_state.picks_made += 1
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
				if advancement_id in game_state.get_advancements() and not game_state.get_advancement_level(advancement_id) < advancement.max_level:
					continue
				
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


#region SynergyDef
func meets(synergy: SynergyDef, levels: Dictionary[StringName, int]) -> bool:
	for req_id in synergy.requirements:
		if synergy.requirements[req_id] > levels.get(req_id, 0):
			return false
	
	return true


func get_completed_by(id: StringName) -> Array[StringName]:
	var valid_synergies : Array[StringName] = []
	var advancement_levels := game_state.advancement_levels.duplicate_deep()
	
	if not advancement_levels.has(id):
		advancement_levels[id] = 0
	
	advancement_levels[id] += 1
	
	for synergy_id in definitions:
		var synergy = definitions[synergy_id]
		if not synergy is SynergyDef or not meets(synergy, advancement_levels):
			continue
		
		valid_synergies.append(synergy_id)
	
	return valid_synergies
#endregion


#region UpgradeTile
func tick(seconds: float) -> void:
	for def in definitions:
		if not definitions[def] is BuildingDef:
			continue
		
		if game_state.has_rock_cooldown(def): # Production Interaction Cooldown
			game_state.tick_rock_cooldown(def, seconds)
		
		if game_state.has_build_boost_cooldown(def): # Build Interaction Cooldown
			game_state.tick_build_boost_cooldown(def, seconds)
			
			if game_state.get_build_boost_cooldown(def) <= 0.0:
				game_state.remove_build_boost_cooldown(def)
		
		if game_state.has_job(def):
			game_state.tick_job(def, seconds)
			continue
		
		var building := definitions[def]
		
		for prod in definitions[building.id].production:
			game_state.resources.add_resource(prod, get_production_rate(building.id, prod) * seconds)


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
#endregion


#region Build Interactions
func get_task_index(id: StringName) -> int:
	return game_state.get_build_boost_counts(id) % 3


func is_boost_ready(id: StringName) -> bool:
	if game_state.has_job(id) and not game_state.has_build_boost_cooldown(id):
		return true
	
	return false


func complete_boost(id: StringName) -> void:
	if not is_boost_ready(id):
		return
	
	var boost_value : float = game_state.get_job(id) * 0.2 # 20% of the remaining total
	var modifier : float = get_modifier("click_power", id)
	game_state.tick_job(id, boost_value * min(click_power * modifier, 1.5)) # Cap the modified click power to +50%
	
	game_state.set_build_boost_cooldown(id, 8.0)
	game_state.add_build_boost_count(id)
#endregion


#region Production Interactions
func hit_rock(id: StringName, building_id: StringName, resource: StringName) -> float:
	if game_state.get_rock_cooldown(id) > 0.0:
		return 0.0
	
	var reward : float = max(1.0, get_production_rate(building_id, resource) * 3.0)
	
	game_state.resources.add_resource(resource, reward)
	game_state.process_hit(id)
	
	return reward
#endregion
