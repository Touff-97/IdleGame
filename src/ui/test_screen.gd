extends State

@onready var fantasy_meter: Panel = $FantasyMeter
@onready var standard_meter: Panel = $StandardMeter
@onready var sci_fi_meter: Panel = $SciFiMeter

@onready var question: Label = $Questionaire/Margin/VBox/Question
@onready var answer_1: Label = $Questionaire/Margin/VBox/Answer1/CheckBox/Label
@onready var answer_2: Label = $Questionaire/Margin/VBox/Answer2/CheckBox/Label
@onready var answer_3: Label = $Questionaire/Margin/VBox/Answer3/CheckBox/Label

@onready var check_1: CheckBox = $Questionaire/Margin/VBox/Answer1/CheckBox
@onready var check_2: CheckBox = $Questionaire/Margin/VBox/Answer2/CheckBox
@onready var check_3: CheckBox = $Questionaire/Margin/VBox/Answer3/CheckBox

@export var questions : Array[TestQuestion]
@export var question_number : int = 1
@export var fantasy_answers : int = 0
@export var standard_answers : int = 0
@export var sci_fi_answers : int = 0

var major : String
var minor : String


func _ready() -> void:
	populate_question(load_question())


func load_question() -> TestQuestion:
	print("[%d/10]" % question_number)
	
	var valid_questions : Array[TestQuestion]
	
	var path := "res://src/questionaire/questions/"
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "" and file_name.get_extension() == "tres":
			print(file_name)
			if not dir.current_is_dir():
				var res_file = ResourceLoader.load(path + file_name)
				
				if not res_file in questions:
					if question_number < 5: # Serve universal questions
						if res_file.alignment == -1:
							valid_questions.append(res_file)
					else: # Serve weighted questions towards influence with a chance of universal ones
						var uni_rand := randf()
						if uni_rand < 0.3:
							if res_file.alignment == -1:
								valid_questions.append(res_file)
						else:
							var rand := randf()
							if res_file.alignment == 0 and fantasy_answers / 10.0 > rand:
								valid_questions.append(res_file)
							elif res_file.alignment == 1 and standard_answers / 10.0 > rand:
								valid_questions.append(res_file)
							elif res_file.alignment == 2 and sci_fi_answers / 10.0 > rand:
								valid_questions.append(res_file)
			
			file_name = dir.get_next()
	else:
		print("An error occurred when trying to access the path.")
	
	question_number += 1
	
	valid_questions.shuffle()
	
	var chosen : TestQuestion = valid_questions.pick_random()
	questions.append(chosen)
	print(questions)
	
	return chosen


func populate_question(q: TestQuestion) -> void:
	question.text = q.question
	
	var answer_order : Array[int] = [1, 2, 3]
	answer_order.shuffle()
	
	#get("answer_%s" % answer_order[0]).text = q.fantasy_answer
	#get("answer_%s" % answer_order[1]).text = q.standard_answer
	#get("answer_%s" % answer_order[2]).text = q.scifi_answer
	answer_1.text = q.fantasy_answer
	answer_2.text = q.standard_answer
	answer_3.text = q.scifi_answer


func _on_continue_button_pressed() -> void:
	if check_1.button_pressed:
		fantasy_answers += 1
	elif check_2.button_pressed:
		standard_answers += 1
	elif check_3.button_pressed:
		sci_fi_answers += 1
	
	if question_number <= 10:
		print("Fantasy Grade: [%d/10]" % fantasy_answers)
		print("Standard Grade: [%d/10]" % standard_answers)
		print("Sci-Fi Grade: [%d/10]" % sci_fi_answers)
		
		var fantasy_panel = fantasy_meter.get("theme_override_styles/panel")
		fantasy_panel.bg_color = Color.from_hsv(0.0, fantasy_answers / 10.0, 1.0)
		var standard_panel = standard_meter.get("theme_override_styles/panel")
		standard_panel.bg_color = Color.from_hsv(0.3, standard_answers / 10.0, 1.0)
		var scifi_panel = sci_fi_meter.get("theme_override_styles/panel")
		scifi_panel.bg_color = Color.from_hsv(0.6, sci_fi_answers / 10.0, 1.0)
		
		populate_question(load_question())
	else:
		print("Fantasy Grade: [%d/10]" % fantasy_answers)
		print("Standard Grade: [%d/10]" % standard_answers)
		print("Sci-Fi Grade: [%d/10]" % sci_fi_answers)
		if fantasy_answers > standard_answers and fantasy_answers >= sci_fi_answers:
			major = "Fantasy"
			if standard_answers > sci_fi_answers:
				minor = "Standard"
			else:
				minor = "Sci-Fi"
		elif standard_answers > fantasy_answers and standard_answers >= sci_fi_answers:
			major = "Standard"
			if fantasy_answers > sci_fi_answers:
				minor = "Fantasy"
			else:
				minor = "Sci-Fi"
		elif sci_fi_answers > fantasy_answers and sci_fi_answers > standard_answers:
			major = "Sci-Fi"
			if standard_answers > fantasy_answers:
				minor = "Standard"
			else:
				minor = "Fantasy"
		
		print("Major influence: %s" % major)
		print("Minor influence: %s" % minor)
		
		push_state.emit(StateStackMachine.STATES.GAME_SCREEN)
