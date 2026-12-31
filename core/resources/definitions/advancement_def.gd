extends Def
class_name AdvancementDef

@export var id : StringName
@export var description : String
@export var target : StringName
@export_enum("production", "build_time", "click_power") var stat : String = "production"
@export var bonus_per_level : float
@export var max_level : int
