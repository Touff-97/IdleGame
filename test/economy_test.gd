extends Control

const BUILDING_BUTTON = preload("uid://c1aet0s8picqx")

@onready var v_box: VBoxContainer = $Panel/Margin/VBox

@onready var ore_label: Label = $Panel/Margin/VBox/OreLabel
@onready var ore_level_label: Label = $Panel/Margin/VBox/OreLevelLabel
@onready var crystal_label: Label = $Panel/Margin/VBox/CrystalLabel
@onready var crystal_level_label: Label = $Panel/Margin/VBox/CrystalLevelLabel
@onready var power_label: Label = $Panel/Margin/VBox/PowerLabel
@onready var power_level_label: Label = $Panel/Margin/VBox/PowerLevelLabel

@export var buildings : Array[BuildingDef]

var game_state : GameState
var simulation : Simulation

var building_buttons : Dictionary[StringName, Button]


func _ready() -> void:
	game_state = GameState.new()
	simulation = Simulation.new()
	simulation.game_state = game_state
	
	for building in buildings:
		simulation.add_building(building)
		var new_button : BuildingButton = BUILDING_BUTTON.instantiate()
		v_box.add_child(new_button)
		
		new_button.setup(building.id)
		new_button.refresh(building.id.capitalize(), simulation.can_afford(building.id))
		
		new_button.buy_requested.connect(_on_buy_button_pressed)
		
		building_buttons[building.id] = new_button
	
	print("Resources: %s" % game_state.resources.get_resources())
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
	print("Definitions: %s" % simulation.definitions)


func _process(delta: float) -> void:
	simulation.tick(delta)
	
	for button_id in building_buttons:
		var button := building_buttons[button_id]
		button.refresh(button_id.capitalize(), simulation.can_afford(button_id))
	
	ore_label.text = "Ore: %.1f" % game_state.resources.get_resource(&"ore")
	ore_level_label.text = "Level: %s" % game_state.levels[&"ore_mine"]
	
	crystal_label.text = "Crystal: %.1f" % game_state.resources.get_resource(&"crystal")
	crystal_level_label.text = "Level: %s" % game_state.levels[&"crystal_mine"]
	
	power_label.text = "Power: %.1f / %.1f (%.1f)" % [ simulation.get_power_demand(), simulation.get_power_supply(), simulation.get_efficiency() ]
	power_level_label.text = "Level: %s" % game_state.levels[&"water_mill"]


func _on_buy_button_pressed(id: StringName) -> void:
	print("Buying %s..." % id)
	simulation.buy(id)
	print("Resources: %s" % game_state.resources.get_resources())
	print("Power Demand: %s" % simulation.get_power_demand())
	print("Power Supply: %s" % simulation.get_power_supply())
	print("Power Efficiency: %s" % simulation.get_efficiency())
	print("Levels: %s" % game_state.levels)
