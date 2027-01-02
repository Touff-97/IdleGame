extends TextureRect

@export var synergy_id : StringName


func _process(_delta: float) -> void:
	var tooltip : String = "%s" % synergy_id
	var synergy : SynergyDef = GameManager.simulation.definitions[synergy_id]
	for req in synergy.requirements:
		tooltip += "\n- %s [%s]" % [  ]
	
	tooltip_text = tooltip
