extends Node

var state : GameState
var simulation : Simulation
var catalog : BuildingCatalog


func _process(delta: float) -> void:
	if not simulation:
		return
	
	simulation.tick(delta)


func start_game(major: StringName, minor: StringName, style: StringName) -> void:
	state = GameState.new()
	simulation = Simulation.new()
	simulation.game_state = state
	catalog = BuildingCatalog.new()
	catalog.buildings = [
		preload("uid://bsjdhfhlbxx1n"),
		preload("uid://tmk6bv3q03nx"),
		preload("uid://cvlac81dcieqo")
	]
	
	state.major_theme = major
	state.minor_theme = minor
	state.playstyle = style
	
	# Adds definitions based on answers
	var new_catalog : BuildingCatalog = BuildingCatalog.new()
	for building in catalog.buildings:
		if not building.major_settings.is_empty() and not major in building.major_settings:
			continue
		elif not building.minor_settings.is_empty() and not minor in building.minor_settings:
			continue
		elif not building.playstyles.is_empty() and not style in building.playstyles:
			continue
		
		new_catalog.buildings.append(building)
		simulation.add_building(building)
	
	catalog = new_catalog
