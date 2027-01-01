extends TextureRect

@onready var level_label: Label = $Panel/Margin/Label

@export var advancement : StringName


func _process(_delta: float) -> void:
	level_label.text = "%s" % GameManager.state.get_advancement_level(advancement)
	tooltip_text = "%s [%s]" % [ advancement, GameManager.state.get_advancement_level(advancement) ]
