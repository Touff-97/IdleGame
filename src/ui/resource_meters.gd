extends HBoxContainer

@onready var population_meter: ResourceMeter = $PopulationMeter
@onready var ore_meter: ResourceMeter = $OreMeter
@onready var crystal_meter: ResourceMeter = $CrystalMeter
@onready var essence_meter: ResourceMeter = $EssenceMeter
@onready var energy_meter: ResourceMeter = $EnergyMeter
@onready var obscurion_meter: ResourceMeter = $ObscurionMeter

@export var bank : Resources


func _ready() -> void:
	bank.resources_changed.connect(_on_resources_changed)
	GameManager.energy_balance_changed.connect(_on_energy_balance_changed)
	GameManager.resources_consumed.connect(_on_resources_consumed)
	GameManager.resources_produced.connect(_on_resources_produced)
	
	_on_resources_changed()


func _on_energy_balance_changed(balance: int) -> void:
	bank.set_resource("energy", balance)


func _on_resources_changed() -> void:
	ore_meter.quantity.text = str(bank.get_resource("ore"))
	crystal_meter.quantity.text = str(bank.get_resource("crystal"))
	essence_meter.quantity.text = str(bank.get_resource("essence"))
	energy_meter.quantity.text = str(bank.get_resource("energy"))
	obscurion_meter.quantity.text = str(bank.get_resource("obscurion"))
	
	GameManager.store_resources(bank)


func _on_resources_consumed(res: Resources) -> void:
	for r in ["ore", "crystal", "essence", "energy", "obscurion"]:
		bank.remove_resource(r, res.get_resource(r))


func _on_resources_produced(res: Resources) -> void:
	for r in ["ore", "crystal", "essence"]:
		bank.add_resource(r, res.get_resource(r) / 3600.0)
