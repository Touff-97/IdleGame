extends Node

var game_state : GameState
var simulation : Simulation


func _ready() -> void:
	game_state = GameState.new()
	game_state.ore = 100.0
	simulation = Simulation.new()
	simulation.game_state = game_state
	
	var ore_mine := load("res://data/buildings/ore_mine.tres")
	simulation.add_building(ore_mine)
	
	var water_mill := load("res://data/buildings/water_mill.tres")
	simulation.add_building(water_mill)
	
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	print("Definitions: %s" % simulation.definitions)
	
	print("Buying %s..." % ore_mine.id)
	simulation.buy(ore_mine.id)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	
	print("Buying %s..." % ore_mine.id)
	simulation.buy(ore_mine.id)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	
	print("Buying %s..." % ore_mine.id)
	simulation.buy(ore_mine.id)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	
	print("Waiting 10 seconds...")
	simulation.tick(10)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	
	print("Buying %s..." % water_mill.id)
	simulation.buy(water_mill.id)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	
	print("Waiting 10 seconds...")
	simulation.tick(10)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
