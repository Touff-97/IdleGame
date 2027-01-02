extends State


func _ready() -> void:
	var choices : Array[StringName] = GameManager.simulation.get_offer()
	for i in range(3):
		var choice_id : StringName = choices[i]
		var choice : AdvancementDef = GameManager.simulation.definitions[choice_id]
		
		var title : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/Title" % (i + 1))
		var description : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/Description" % (i + 1))
		var level_change : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/LevelChange" % (i + 1))
		var target : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/VBox/Target" % (i + 1))
		var stat : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/VBox/Stat" % (i + 1))
		var multiplier : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/VBox/Multiplier" % (i + 1))
		var unlocks : Label = get_node("Panel/Margin/VBox/HBox/Advancement%s/Margin/VBox/Unlocks" % (i + 1))
		
		title.text = choice_id.capitalize()
		description.text = choice.description
		
		var level := GameManager.state.get_advancement_level(choice_id) if choice_id in GameManager.state.get_advancements() else 0
		var next_level := level + 1
		
		level_change.text = "%s → %s" % [ level, next_level ]
		target.text = choice.target.capitalize()
		stat.text = choice.stat.capitalize()
		multiplier.text = "x%0.1f" % GameManager.simulation.get_modifier(choice.stat, choice.target)
		unlocks.text = "Unlocks: %s" % GameManager.simulation.get_completed_by(choice_id) if not GameManager.simulation.get_completed_by(choice_id).is_empty() else ""
		print(GameManager.simulation.get_completed_by(choice_id))


func _on_advancement_chosen_pressed(index: int) -> void:
	GameManager.simulation.choose(GameManager.simulation.get_offer()[index - 1])
	pop_state.emit()
