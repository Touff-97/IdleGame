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
@onready var upgrade_to_level: Label = $UpgradeOverlay/Header/Margin/UpgradeToLevel

@onready var tick_timer: Timer = $TickTimer
@onready var production_timer: Timer = $ProductionTimer

@export var building : BuildingDef

signal inspected


################################ SIGNALS ################################
#########################################################################
func _ready() -> void:
	if not building:
		return
	
	GameManager.simulation.add_building(building)
	add_to_group(building.upgrade_type)
	item_name_label.text = building.id.capitalize()


func _process(_delta: float) -> void:
	if not building:
		return
	
	if int(quantity_label.text) < GameManager.state.get_level(building.id):
		quantity_label.text = "%d" % GameManager.state.get_level(building.id)
	
	print(GameManager.simulation.get_status(building.id))
	match GameManager.simulation.get_status(building.id):
		0: # Available
			disabled(false)
			locked(false)
			upgrading(false)
			
			upgrade_button.visible = true
			item_name.visible = true
			quantity.visible = true
		1: # Not registered or unlocked
			locked(true)
			
			upgrade_button.visible = false
			item_name.visible = true
			quantity.visible = false
		2: # Doesn't meet requirements
			disabled(true)
			
			upgrade_button.visible = false
			item_name.visible = true
			quantity.visible = true
		3: # Is currently upgrading
			upgrading(true)
			
			upgrade_button.visible = false
			item_name.visible = false
			quantity.visible = true
			
			var remaining_time : float = GameManager.state.get_job(building.id)
			var hours : int = floor(remaining_time / 3600.0)
			var minutes : int = floor(remaining_time / 60.0) - (hours * 60)
			var seconds : int = floor(remaining_time - (hours * 3600) - (minutes * 60))
			upgrade_time_label.text = "%dh %dm %ds" % [ hours, minutes, seconds ] if remaining_time >= 3600 else "%dm %ds" % [ minutes, seconds ] if remaining_time >= 60 else "%ds" % seconds 
		4: # A building of its category is upgrading
			disabled(true)
			
			upgrade_button.visible = false
			item_name.visible = true
			quantity.visible = true
		5: # Unaffordable
			disabled(true)
			upgrading(false)
			
			upgrade_button.visible = false
			item_name.visible = true
			quantity.visible = true
		


func _on_pressed() -> void:
	inspected.emit()


func _on_upgrade_button_pressed() -> void:
	GameManager.simulation.buy(building.id)
	upgrade_to_level.text = "%d" % (GameManager.state.get_level(building.id) + 1)


################################ HELPERS ################################
#########################################################################


func disabled(_is_disabled: bool) -> void:
	disable_overlay.visible = _is_disabled


func locked(is_locked: bool) -> void:
	locked_overlay.visible = is_locked


func upgrading(is_upgrading: bool) -> void:
	upgrade_overlay.visible = is_upgrading
	disable_overlay.modulate = Color(1, 1, 1, int(not is_upgrading))
