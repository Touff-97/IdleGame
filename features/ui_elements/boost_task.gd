extends Control
class_name BoostTask

@onready var progress_bar: ProgressBar = $ProgressBar

@export_range(0.0, 1.0, 0.001) var progress : float = 0.0

signal completed


func add_progress(amount: float) -> void:
	progress += amount
	progress_bar.value = progress
	
	if progress >= progress_bar.max_value:
		completed.emit()
