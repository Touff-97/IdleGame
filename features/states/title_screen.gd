extends State


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and is_active:
		push_state.emit(StateStackMachine.STATES.TEST_SCREEN)
