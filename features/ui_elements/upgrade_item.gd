extends TextureButton
class_name UpgradeItem

@onready var upgrade_button: TextureButton = $UpgradeButton
@onready var item_name: Panel = $ItemName
@onready var item_name_label: Label = $ItemName/Margin/Label
@onready var quantity: Panel = $Quantity
@onready var quantity_label: Label = $Quantity/Margin/Label

@onready var upgrade_overlay: ColorRect = $UpgradeOverlay
@onready var locked_overlay: ColorRect = $LockedOverlay
@onready var disable_overlay: ColorRect = $DisableOverlay

@onready var upgrade_timer: Timer = $UpgradeTimer
@onready var upgrade_time_label: Label = $UpgradeOverlay/UpgradeTime
@onready var upgrade_to_level: Label = $UpgradeOverlay/Header/UpgradeToLevel

@onready var tick_timer: Timer = $TickTimer
@onready var production_timer: Timer = $ProductionTimer

@export var building : BuildingDef

var upgrade_elapsed_time : int = 0

signal inspected


################################ SIGNALS ################################
#########################################################################
func _ready() -> void:
	if building:
		GameManager.simulation.add_building(building)
		
		add_to_group(building.upgrade_type)
		
		if GameManager.simulation.has_definition(building.id):
			unlock()
		
		if not GameManager.simulation.can_afford(building.id):
			disable()
		
		if is_unlocked() and is_built():
			production_timer.start()


func _on_pressed() -> void:
	inspected.emit()


func _on_upgrade_button_pressed() -> void:
	GameManager.simulation.buy(building.id)
	GameManager.unlock_upgrade(building)
	
	var upgrade_time : float = GameManager.simulation.get_upgrade_time(building.id)
	var hours : int = floor(upgrade_time/ 3600.0)
	var minutes : int = floor(upgrade_time / 60.0) - (hours * 60)
	var seconds : int = floor(upgrade_time - (hours * 3600) - (minutes * 60))
	upgrade_time_label.text = "%dh %dm %ds" % [ hours, minutes, seconds ] if (upgrade_time - upgrade_elapsed_time) >= 3600 else "%dm %ds" % [ minutes, seconds ] if (upgrade_time - upgrade_elapsed_time) >= 60 else "%ds" % seconds 
	
	upgrade_to_level.text = "%d" % GameManager.state.get_level(building.id)
	
	upgrade_button.hide()
	item_name.hide()
	upgrade_overlay.show()
	
	disable_overlay.modulate = Color(1,1,1,0)
	
	upgrade_timer.start(building.upgrade_time)
	tick_timer.start()


func _on_upgrade_timer_timeout() -> void:
	for up in get_tree().get_nodes_in_group(building.upgrade_type):
		if not up.building == building:
			up.enable()
	
	tick_timer.stop()
	if production_timer.is_stopped():
		production_timer.start()
	
	upgrade_elapsed_time = 0
	upgrade_overlay.hide()
	
	quantity_label.text = "%d" % GameManager.state.get_level(building.id)
	
	upgrade_button.show()
	disable_overlay.modulate = Color(1,1,1,1)
	
	if not GameManager.simulation.can_afford(building.id):
		disable()


func _on_tick_timer_timeout() -> void:
	upgrade_elapsed_time += 1
	
	var upgrade_time : float = GameManager.simulation.get_upgrade_time(building.id)
	var hours : int = floor((upgrade_time - upgrade_elapsed_time) / 3600.0)
	var minutes : int = floor((upgrade_time - upgrade_elapsed_time) / 60.0) - (hours * 60)
	var seconds : int = floor((upgrade_time - upgrade_elapsed_time) - (hours * 3600) - (minutes * 60))
	upgrade_time_label.text = "%dh %dm %ds" % [ hours, minutes, seconds ] if (upgrade_time - upgrade_elapsed_time) >= 3600 else "%dm %ds" % [ minutes, seconds ] if (upgrade_time - upgrade_elapsed_time) >= 60 else "%ds" % seconds 


func _on_production_timer_timeout() -> void:
	if is_unlocked():
		GameManager.simulation.tick_building(building, production_timer.wait_time)


################################ HELPERS ################################
#########################################################################
func is_built(id: StringName = building.id) -> bool:
	return GameManager.state.get_level(id) > 0


func disable() -> void:
	if is_unlocked():
		upgrade_button.hide()
		item_name.show()
		disable_overlay.show()


func enable() -> void:
	if is_unlocked():
		upgrade_button.show()
		item_name.show()
		disable_overlay.hide()


func is_unlocked() -> bool:
	for requirement in building.upgrade_requirements:
		if not GameManager.simulation.has_definition(requirement):
			print("Upgrade requirement is not found")
			return false
		
		if not is_built(requirement):
			print("Upgrade requirement is not built")
			return false
		
		if not GameManager.state.get_level(requirement) < building.upgrade_requirements[requirement]:
			print("Upgrade requirement does not meet the level needed")
			return false
	
	return true


func unlock() -> void:
	if is_unlocked():
		locked_overlay.hide()
		upgrade_button.show()
		item_name.show()
		quantity.show()
