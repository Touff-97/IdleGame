extends Control
class_name State

@export var is_main : bool = true
@export var pop_state_on_click : bool = false
@export var is_active : bool = true:
	set(value):
		is_active = value
		has_activated.emit()

signal push_state(state)
signal pop_state
signal reset_to_first_state
signal has_activated


func _ready() -> void:
	gui_input.connect(_on_gui_input)


func _on_gui_input(event: InputEvent) -> void:
	if pop_state_on_click and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pop_state.emit()
