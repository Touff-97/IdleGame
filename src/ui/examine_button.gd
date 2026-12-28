extends Button

@export var root : String
@export var file_system : FileDialog


func _on_pressed() -> void:
	file_system.root_subfolder = root
	file_system.show()
