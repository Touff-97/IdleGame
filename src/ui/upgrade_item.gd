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
@onready var upgrade_time: Label = $UpgradeOverlay/UpgradeTime
@onready var upgrade_to_level: Label = $UpgradeOverlay/Header/UpgradeToLevel

@onready var tick_timer: Timer = $TickTimer
@onready var production_timer: Timer = $ProductionTimer

@export var item : UpgradableItem

var upgrade_elapsed_time : int = 0

signal inspected
signal upgraded


################################ SIGNALS ################################
#########################################################################
func _ready() -> void:
	add_to_group(item.upgrade_type)
	
	if GameManager.has_upgrade(item.upgrade_name):
		unlock()
	
	if is_unlocked() and is_built():
		production_timer.start()
	
	GameManager.resources_stored.connect(_on_resources_stored)


func _on_resources_stored(resources: Resources):
	if  resources.ore < item.upgrade_cost.ore or \
		resources.crystal < item.upgrade_cost.crystal or \
		resources.essence < item.upgrade_cost.essence or \
		resources.energy < item.upgrade_cost.energy or \
		resources.obscurion < item.upgrade_cost.obscurion:
			disable()


func _on_pressed() -> void:
	inspected.emit()


func _on_upgrade_button_pressed() -> void:
	GameManager.consume_resources(item.upgrade_cost)
	GameManager.unlock_upgrade(item)
	
	print("upgrade")
	print(upgrade_elapsed_time)
	item.level_up()
	
	var hours : int = floor(item.upgrade_time/ 3600.0)
	var minutes : int = floor(item.upgrade_time / 60.0) - (hours * 60)
	var seconds : int = item.upgrade_time - (hours * 3600) - (minutes * 60)
	upgrade_time.text = "%dh %dm %ds" % [ hours, minutes, seconds ] if (item.upgrade_time - upgrade_elapsed_time) >= 3600 else "%dm %ds" % [ minutes, seconds ] if (item.upgrade_time - upgrade_elapsed_time) >= 60 else "%ds" % seconds 
	
	upgrade_to_level.text = "%d" % item.upgrade_level
	
	upgrade_button.hide()
	item_name.hide()
	upgrade_overlay.show()
	
	disable_overlay.modulate = Color(1,1,1,0)
	
	upgrade_timer.start(item.upgrade_time)
	tick_timer.start()


func _on_upgrade_timer_timeout() -> void:
	for up in get_tree().get_nodes_in_group(item.upgrade_type):
		if not up.item == item:
			up.enable()
	
	tick_timer.stop()
	if production_timer.is_stopped():
		production_timer.start()
	
	upgrade_elapsed_time = 0
	upgrade_overlay.hide()
	
	quantity_label.text = "%d" % item.upgrade_level
	
	upgrade_button.show()
	disable_overlay.modulate = Color(1,1,1,1)
	
	GameManager.upgraded()


func _on_tick_timer_timeout() -> void:
	upgrade_elapsed_time += 1
	
	var hours : int = floor((item.upgrade_time - upgrade_elapsed_time) / 3600.0)
	var minutes : int = floor((item.upgrade_time - upgrade_elapsed_time) / 60.0) - (hours * 60)
	var seconds : int = (item.upgrade_time - upgrade_elapsed_time) - (hours * 3600) - (minutes * 60)
	upgrade_time.text = "%dh %dm %ds" % [ hours, minutes, seconds ] if (item.upgrade_time - upgrade_elapsed_time) >= 3600 else "%dm %ds" % [ minutes, seconds ] if (item.upgrade_time - upgrade_elapsed_time) >= 60 else "%ds" % seconds 


func _on_production_timer_timeout() -> void:
	print("produce")
	if is_unlocked():
		GameManager.produce_resources(item.upgrade_production)


################################ HELPERS ################################
#########################################################################
func is_built() -> bool:
	return item.upgrade_level > 0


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
	#if not GameManager.has_upgrade(item): # Upgrade is not unlocked
		#print("Upgrade is not unlocked")
		#return false
	for requirement in item.upgrade_requirements:
		if not GameManager.has_upgrade(requirement):
			print("Upgrade does not meet the requirements")
			return false
	return true


func unlock() -> void:
	if is_unlocked():
		locked_overlay.hide()
		upgrade_button.show()
		item_name.show()
		quantity.show()
