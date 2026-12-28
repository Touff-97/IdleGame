extends GraphNode

@onready var item_name: Label = $ItemName

@export var tech_item : UpgradableItem:
	set(value):
		tech_item = value
		await ready
		item_name.text = str(tech_item.upgrade_name)
