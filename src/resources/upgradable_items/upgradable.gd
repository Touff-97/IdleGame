extends Resource
class_name UpgradableItem

@export_group("Upgrade", "upgrade_")
@export var upgrade_name : StringName
@export var upgrade_description : String
@export_enum("root", "buildings", "exploration", "gouvernment", "investigation", "military") var upgrade_type : String = "buildings"
@export_enum("root", "fantasy", "standard", "scifi") var upgrade_genre : String = "standard"
@export var upgrade_texture : Texture = preload("uid://ytkvgl61a3lj")
@export var upgrade_level : int = 0
@export var upgrade_time : int = 0 # in seconds
@export var upgrade_cost : Resources
@export var upgrade_production : Resources
@export var upgrade_requirements : Array[StringName] = []


func level_up() -> void:
	upgrade_level += 1
	
	print(upgrade_cost.ore)
	
	upgrade_cost.ore *= 2
	upgrade_cost.crystal *= 2
	upgrade_cost.essence *= 2
	upgrade_cost.energy *= 2
	upgrade_cost.obscurion *= 2
	
	print(upgrade_cost.ore)
	print(upgrade_production.ore)
	
	upgrade_production.ore *= 1.5
	upgrade_production.crystal *= 1.5
	upgrade_production.essence *= 1.5
	upgrade_production.energy *= 1.5
	upgrade_production.obscurion *= 1.5
	
	print(upgrade_production.ore)
