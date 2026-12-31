extends State

const UPGRADE_ITEM = preload("uid://cp51srbp85lmv")

@onready var gui: CanvasLayer = $GUI
@onready var h_flow: HFlowContainer = $GUI/Margin/VBox/Upgrades/HFlow


func _ready() -> void:
	super()
	
	for definition in GameManager.simulation.definitions:
		if not GameManager.simulation.definitions[definition] is BuildingDef:
			continue
		
		var new_item : UpgradeItem = UPGRADE_ITEM.instantiate()
		new_item.building = GameManager.simulation.definitions[definition]
		h_flow.add_child(new_item)
		
		new_item.pressed.connect(GameManager.simulation.boost.bind(definition))
	
	_on_category_pressed(&"resources")


func _process(_delta: float) -> void:
	gui.visible = is_active
	
	if is_active and GameManager.simulation.has_pending_choice():
		push_state.emit(StateStackMachine.STATES.CHOOSE_ADVANCEMENTS_SCREEN)


func _on_category_pressed(category: StringName) -> void:
	for child: UpgradeItem in h_flow.get_children():
		child.visible = child.building.upgrade_type == category
