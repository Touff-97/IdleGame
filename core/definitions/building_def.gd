extends Resource
class_name BuildingDef

@export var id : StringName
@export var base_cost : Dictionary[StringName, float]
@export var upgrade_time : float
@export_enum("root", "resources", "buildings", "exploration", "gouvernment", "investigation", "military") var upgrade_type : String
@export var major_settings : Array[StringName]
@export var minor_settings : Array[StringName]
@export var playstyles : Array[StringName]
@export var upgrade_requirements : Dictionary[StringName, int]
@export var growth : float
@export var production : Dictionary[StringName, float]
@export var power_supply : float
@export var power_demand : float
