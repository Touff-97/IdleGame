extends Control
class_name StateStackMachine

enum STATES {
	TITLE_SCREEN,
	TEST_SCREEN,
	GAME_SCREEN,
	TECH_TREE_SCREEN,
	CHOOSE_ADVANCEMENTS_SCREEN,
	#INVENTORY,
	#COOKING,
	#END_SCREEN,
	#LOG_HISTORY,
	#LEADERBOARD
}

var states : Dictionary = {
	STATES.TITLE_SCREEN: preload("uid://dciwvogbgx65t"),
	STATES.TEST_SCREEN: preload("uid://ca5v5bdaw1wux"),
	STATES.GAME_SCREEN: preload("uid://dv8e843qwoq40"),
	STATES.CHOOSE_ADVANCEMENTS_SCREEN: preload("uid://bcs26ig1rurq0")
	#STATES.PAUSE_SCREEN: preload("uid://dax76xacs0ft6"),
	#STATES.INVENTORY: preload("uid://bxac2f67ux171"),
	#STATES.COOKING: preload("uid://c0s6efcw0tc3u"),
	#STATES.END_SCREEN: preload("uid://6ctlb0p032dn"),
	#STATES.LOG_HISTORY: preload("uid://6w5d2fo5ytml"),
	#STATES.LEADERBOARD: preload("uid://cm0ar4f18d85d")
}

@export var initial_state : STATES = STATES.TITLE_SCREEN
@export var background : ColorRect


func _ready() -> void:
	push_state(initial_state)


func push_state(state: STATES) -> void:
	var new_state : State = states[state].instantiate()
	new_state.push_state.connect(push_state)
	new_state.pop_state.connect(pop_state)
	new_state.reset_to_first_state.connect(reset_to_first_state)
	add_child(new_state, true)
	call_deferred("set_active_status")
	
	new_state.z_index = get_main_states_count()
	background.z_index = get_main_states_count()


func pop_state() -> void:
	var state := get_topmost_state()
	remove_child(state)
	call_deferred("set_active_status")
	state.queue_free()
	
	background.z_index = get_main_states_count()


func reset_to_first_state() -> void:
	for n in range(get_child_count() - 1, 0, -1):
		get_child(n).pop_state.emit()


func get_topmost_state() -> State:
	if get_child_count() <= 0:
		return null
	
	return get_child(-1)


func get_main_states_count() -> int:
	var count : int = 0
	for child: State in get_children():
		if child.is_main:
			count += 1
	
	return count


func set_active_status() -> void:
	for child in get_children():
		child.is_active = (child == get_topmost_state())
