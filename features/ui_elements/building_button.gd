extends Button
class_name BuildingButton

@export var id : StringName

signal buy_requested(id: StringName)


func _on_pressed() -> void:
	buy_requested.emit(id)


func setup(new_id: StringName) -> void:
	id = new_id


func refresh(new_text: String, affordable: bool) -> void:
	text = new_text
	disabled = not affordable
