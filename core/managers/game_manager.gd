extends Node

var state : GameState
var simulation : Simulation


func _ready() -> void:
	state = GameState.new()
	simulation = Simulation.new()
	simulation.game_state = state


func _process(delta: float) -> void:
	simulation.tick(delta)
