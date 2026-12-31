extends State


func _ready() -> void:
	var choices : Array[StringName] = GameManager.simulation.get_offer()
	for i in range(3):
		var choice : AdvancementDef = GameManager.simulation.definitions[choices[i]]
		
		var title : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/Title" % (i + 1))
		var description : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/Description" % (i + 1))
		var target : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/HBox/Target" % (i + 1))
		var stat : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/HBox/Stat" % (i + 1))
		var multiplier : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/HBox/Multiplier" % (i + 1))
		
		title.text = choice.id.capitalize()
		description.text = choice.description
		target.text = choice.target
		stat.text = choice.stat
		multiplier.text = "x%0.1f" % choice.multiplier


func _on_advancement_chosen_pressed(index: int) -> void:
	GameManager.simulation.choose(GameManager.simulation.get_offer()[index - 1])
	pop_state.emit()
