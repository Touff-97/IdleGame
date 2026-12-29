extends Resource
class_name TestQuestion

@export_category("Question")
@export var question : String
@export_category("Answer")
@export var fantasy_answer : String
@export var standard_answer : String
@export var scifi_answer : String
@export_category("Alignment")
@export_enum("Universal:-1", "Fantasy:0", "Standard:1", "Scifi:2") var alignment : int = -1


func get_influence_type(answer: String) -> int:
	if answer == fantasy_answer:
		return 0
	elif answer == standard_answer:
		return 1
	elif answer == scifi_answer:
		return 2
	else:
		return -1
