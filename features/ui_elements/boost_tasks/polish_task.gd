extends BoostTask


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		add_progress(event.relative.length() / 1500.0)
