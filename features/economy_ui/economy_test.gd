extends Control

@onready var ore_label: Label = $HBox/OreMine/Margin/VBox/OreLabel
@onready var ore_level_label: Label = $HBox/OreMine/Margin/VBox/LevelLabel
@onready var buy_ore_button: Button = $HBox/OreMine/Margin/VBox/BuyButton

@onready var power_label: Label = $HBox/WaterMill/Margin/VBox/PowerLabel
@onready var power_level_label: Label = $HBox/WaterMill/Margin/VBox/LevelLabel
@onready var buy_power_button: Button = $HBox/WaterMill/Margin/VBox/BuyButton

var game_state : GameState
var simulation : Simulation


func _ready() -> void:
	game_state = GameState.new()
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
	
	buy_ore_button.text = "Buy (%0.1f)" % simulation.get_cost(&"ore_mine")
	buy_power_button.text = "Buy (%0.1f)" % simulation.get_cost(&"water_mill")


func _process(delta: float) -> void:
	simulation.tick(delta)
	
	buy_ore_button.disabled = game_state.ore < simulation.get_cost(&"ore_mine")
	buy_power_button.disabled = game_state.ore < simulation.get_cost(&"water_mill")
	
	ore_label.text = "Ore: %.1f" % game_state.ore
	ore_level_label.text = "Level: %s" % game_state.levels[&"ore_mine"]
	buy_ore_button.text = "Buy (%.1f)" % simulation.get_cost(&"ore_mine")
	
	power_label.text = "Power: %.1f / %.1f (%.1f)" % [ simulation.get_power_demand(), simulation.get_power_supply(), simulation.get_efficiency() ]
	power_level_label.text = "Level: %s" % game_state.levels[&"water_mill"]
	buy_power_button.text = "Buy (%.1f)" % simulation.get_cost(&"water_mill")


func _on_buy_button_pressed(id: StringName) -> void:
	print("Buying %s..." % id)
	simulation.buy(id)
	print("Ore: %s" % game_state.ore)
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
