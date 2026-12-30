extends HBoxContainer

@onready var population_meter: ResourceMeter = $PopulationMeter
@onready var ore_meter: ResourceMeter = $OreMeter
@onready var crystal_meter: ResourceMeter = $CrystalMeter
@onready var essence_meter: ResourceMeter = $EssenceMeter
@onready var energy_meter: ResourceMeter = $EnergyMeter
@onready var obscurion_meter: ResourceMeter = $ObscurionMeter


func _ready() -> void:
	GameManager.state.resources.resources_changed.connect(_on_resources_changed)
	_on_resources_changed()


func _on_resources_changed() -> void:
	population_meter.quantity.text = "%d" % GameManager.state.population
	ore_meter.quantity.text = "%.1f" % GameManager.state.resources.get_resource(&"ore")
	crystal_meter.quantity.text = "%.1f" % GameManager.state.resources.get_resource(&"crystal")
	essence_meter.quantity.text = "%.1f" % GameManager.state.resources.get_resource(&"essence")
	energy_meter.quantity.text = "%.1f/%.1f" % [ GameManager.simulation.get_power_demand(), GameManager.simulation.get_power_supply() ]
	obscurion_meter.quantity.text = "%.1f" % GameManager.state.resources.get_resource(&"obscurion")
