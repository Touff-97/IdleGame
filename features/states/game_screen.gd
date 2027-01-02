extends State

const SYNERGY_TOKEN = preload("uid://j74jgobvvblb")
const UPGRADE_ITEM = preload("uid://cp51srbp85lmv")

@onready var gui: CanvasLayer = $GUI
@onready var synergies: HBoxContainer = $GUI/Margin/VBox/Top/Synergies
@onready var h_flow: HFlowContainer = $GUI/Margin/VBox/Upgrades/HFlow


func _ready() -> void:
	super()
	
	for definition in GameManager.simulation.definitions:
		if not GameManager.simulation.definitions[definition] is BuildingDef:
			continue
		
		var new_item : UpgradeItem = UPGRADE_ITEM.instantiate()
		new_item.building = GameManager.simulation.definitions[definition]
		h_flow.add_child(new_item)
	
	_on_category_pressed(&"resources")


func _process(_delta: float) -> void:
	gui.visible = is_active
	if not is_active:
		return
	
	if GameManager.simulation.has_pending_choice():
		push_state.emit(StateStackMachine.STATES.CHOOSE_ADVANCEMENTS_SCREEN)
	
	if GameManager.state.get_synergies().size() > synergies.get_child_count():
		for child in synergies.get_children():
			child.queue_free()
		
		for synergy_id in GameManager.state.get_synergies():
			var new_synergy := SYNERGY_TOKEN.instantiate()
			new_synergy.synergy_id = synergy_id
			synergies.add_child(new_synergy)


func _on_category_pressed(category: StringName) -> void:
	for child: UpgradeItem in h_flow.get_children():
		child.visible = child.building.upgrade_type == category
