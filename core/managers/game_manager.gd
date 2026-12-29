extends Node

var state : GameState
var simulation : Simulation


func _ready() -> void:
	state = GameState.new()
	simulation = Simulation.new()
	simulation.game_state = state


func unlock_upgrade(building: BuildingDef) -> void:
	if not simulation.has_definition(building.id):
		simulation.add_building(building)
	
	for up in get_tree().get_nodes_in_group(building.upgrade_type):
		if not up.building == building:
			up.disable()
