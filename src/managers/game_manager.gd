extends Node

@export var unlocked_upgrades : Array[UpgradableItem]

signal energy_balance_changed(bal: int)
signal resources_consumed(res: Resources)
signal resources_produced(res: Resources)
signal resources_stored(res: Resources)


func _ready() -> void:
	unlocked_upgrades.append(preload("uid://bxmrafc5djsju"))


func unlock_upgrade(upgrade: UpgradableItem) -> void:
	if not upgrade in unlocked_upgrades:
		unlocked_upgrades.append(upgrade)
	
	for up in get_tree().get_nodes_in_group(upgrade.upgrade_type):
		if not up.item == upgrade:
			up.disable()


func upgraded() -> void:
	var balance : int = 0
	for up: UpgradeItem in get_tree().get_nodes_in_group("upgrade"):
		balance += up.item.upgrade_production.energy
	
	print(balance)
	energy_balance_changed.emit(balance)


func has_upgrade(upgrade: StringName) -> bool:
	for up in unlocked_upgrades:
		if upgrade == up.upgrade_name:
			return true
	return false


func consume_resources(resources: Resources) -> void:
	resources_consumed.emit(resources)


func produce_resources(resources: Resources) -> void:
	resources_produced.emit(resources)


func store_resources(resources: Resources) -> void:
	resources_stored.emit(resources)
