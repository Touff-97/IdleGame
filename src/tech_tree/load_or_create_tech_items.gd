extends PopupPanel

@onready var path_edit: LineEdit = $MarginContainer/VBox/LoadItem/PathEdit

@onready var name_field: LineEdit = $MarginContainer/VBox/Scroll/VBox/NameField
@onready var description_field: TextEdit = $MarginContainer/VBox/Scroll/VBox/DescriptionField
@onready var type: OptionButton = $MarginContainer/VBox/Scroll/VBox/Type/Options
@onready var genre: OptionButton = $MarginContainer/VBox/Scroll/VBox/Genre/Options
@onready var texture: LineEdit = $MarginContainer/VBox/Scroll/VBox/Texture/Path
@onready var level: SpinBox = $"MarginContainer/VBox/Scroll/VBox/Level&Time/Level/SpinBox"
@onready var time: SpinBox = $"MarginContainer/VBox/Scroll/VBox/Level&Time/Time/SpinBox"
@onready var ore_cost: SpinBox = $MarginContainer/VBox/Scroll/VBox/Cost/VBox/Ore/SpinBox
@onready var crystal_cost: SpinBox = $MarginContainer/VBox/Scroll/VBox/Cost/VBox/Crystal/SpinBox
@onready var essence_cost: SpinBox = $MarginContainer/VBox/Scroll/VBox/Cost/VBox/Essence/SpinBox
@onready var energy_cost: SpinBox = $MarginContainer/VBox/Scroll/VBox/Cost/VBox/Energy/SpinBox
@onready var obscurion_cost: SpinBox = $MarginContainer/VBox/Scroll/VBox/Cost/VBox/Obscurion/SpinBox
@onready var ore_production: SpinBox = $MarginContainer/VBox/Scroll/VBox/Production/VBox/Ore/SpinBox
@onready var crystal_production: SpinBox = $MarginContainer/VBox/Scroll/VBox/Production/VBox/Crystal/SpinBox
@onready var essence_production: SpinBox = $MarginContainer/VBox/Scroll/VBox/Production/VBox/Essence/SpinBox
@onready var energy_production: SpinBox = $MarginContainer/VBox/Scroll/VBox/Production/VBox/Energy/SpinBox
@onready var obscurion_production: SpinBox = $MarginContainer/VBox/Scroll/VBox/Production/VBox/Obscurion/SpinBox

@export var item_path : String
@export var item : UpgradableItem

signal item_selected(i: UpgradableItem)


func _on_load_tech_item_dialog_file_selected(path: String) -> void:
	item_path = path


func _on_load_tech_item_dialog_confirmed() -> void:
	var ext := item_path.get_extension()
	if ext == "tres":
		path_edit.text = item_path
		item = load(item_path)
		auto_populate_fields()
	elif ext == "jpg" or ext == "png" or ext == "svg":
		texture.text = item_path


func _on_done_button_pressed() -> void:
	if not item:
		print("creating new item")
		var new_item := UpgradableItem.new()
		new_item.upgrade_name = name_field.text
		new_item.upgrade_description = description_field.text
		new_item.upgrade_type = type.get_item_text(type.selected)
		new_item.upgrade_genre = genre.get_item_text(genre.selected)
		new_item.upgrade_texture = load(texture.text)
		new_item.upgrade_level = level.value
		new_item.upgrade_time = time.value
		new_item.upgrade_cost = Resources.new()
		new_item.upgrade_cost.ore = ore_cost.value
		new_item.upgrade_cost.crystal = crystal_cost.value
		new_item.upgrade_cost.essence = essence_cost.value
		new_item.upgrade_cost.energy = energy_cost.value
		new_item.upgrade_cost.obscurion = obscurion_cost.value
		new_item.upgrade_production = Resources.new()
		new_item.upgrade_production.ore = ore_production.value
		new_item.upgrade_production.crystal = crystal_production.value
		new_item.upgrade_production.essence = essence_production.value
		new_item.upgrade_production.energy = energy_production.value
		new_item.upgrade_production.obscurion = obscurion_production.value
		
		save_upgrade_resource(new_item)
		
		item = new_item
	
	item_selected.emit(item)


func auto_populate_fields() -> void:
	name_field.text = item.upgrade_name
	description_field.text = item.upgrade_description
	type.selected = 0 if item.upgrade_type == "root" else 1 if item.upgrade_type == "buildings" else 2 if item.upgrade_type == "investigation" else 3 if item.upgrade_type == "military" else 4
	genre.selected = 0 if item.upgrade_genre == "root" else 1 if item.upgrade_genre == "fantasy" else 2 if item.upgrade_genre == "standard" else 3
	texture.text = item.upgrade_texture.resource_path
	level.value = item.upgrade_level
	time.value = item.upgrade_time
	ore_cost.value = item.upgrade_cost.ore
	crystal_cost.value = item.upgrade_cost.crystal
	essence_cost.value = item.upgrade_cost.essence
	energy_cost.value = item.upgrade_cost.energy
	obscurion_cost.value = item.upgrade_cost.obscurion
	ore_production.value = item.upgrade_production.ore
	crystal_production.value = item.upgrade_production.crystal
	essence_production.value = item.upgrade_production.essence
	energy_production.value = item.upgrade_production.energy
	obscurion_production.value = item.upgrade_production.obscurion


func save_upgrade_resource(upgrade: UpgradableItem) -> void:
	var err := ResourceSaver.save(upgrade, "res://src/upgrades/%s/%s_%s.tres" % [ upgrade.upgrade_type, upgrade.upgrade_genre, upgrade.upgrade_name ])
	if err == OK:
		print("Upgrade resource saved!")
	else:
		printerr("Upgrade saving failed with code %d" % err)
