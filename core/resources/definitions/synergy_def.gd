extends Def
class_name SynergyDef

@export var id : StringName
@export var description : String
@export var requirements : Dictionary[StringName, int]
@export var target : StringName
@export_enum("production", "build_time", "click_power") var stat : String = "production"
@export var bonus : float
