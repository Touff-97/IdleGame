extends BoostTask

var last_angle : float = 0.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.button_mask and not event.button_mask == 0:
			var angle : float = (event.position - size / 2.0).angle()
			var change := angle_difference(last_angle, angle)
			
			add_progress(abs(change) / (TAU * 81))
			last_angle = angle
		
		if event.is_released():
			last_angle = 0.0
