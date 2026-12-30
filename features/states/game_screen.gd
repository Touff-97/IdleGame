extends State

const UPGRADE_ITEM = preload("uid://cp51srbp85lmv")

@onready var h_flow: HFlowContainer = $GUI/Margin/VBox/Upgrades/HFlow


func _ready() -> void:
	super()
	
	for definition in GameManager.simulation.definitions:
		var new_item := UPGRADE_ITEM.instantiate()
		new_item.building = GameManager.simulation.definitions[definition]
		h_flow.add_child(new_item)
	
	_on_category_pressed(&"resources")


func _on_category_pressed(category: StringName) -> void:
	for child: UpgradeItem in h_flow.get_children():
		child.visible = child.building.upgrade_type == category
