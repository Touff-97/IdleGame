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
		preload("uid://cvlac81dcieqo"),
		preload("uid://c77dk65np06q6"),
		preload("uid://bdbywg4kmiiuj")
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
	
	var advancements := [
		preload("uid://dsxkxdukwllss"),
		preload("uid://cyj2ou3i7v62j"),
		preload("uid://2snwyqv36rfi"),
		preload("uid://d1fm7ku4gbhhf"),
		preload("uid://c26x36f2foj2m"),
		preload("uid://biest032225eo")
	]
	
	for adv in advancements:
		simulation.add_advancement(adv)
	
	var synergies := [
		preload("uid://cau8y0nf64qil"),
		preload("uid://cd5daw1bbl35")
	]
	
	for syn in synergies:
		simulation.add_synergy(syn)
