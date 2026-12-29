extends Node3D


func _process(delta: float) -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(self, "rotation", Vector3(rotation.x, rotation.y + deg_to_rad(0.005), rotation.z), delta)
