extends State

@onready var fantasy_meter: Panel = $FantasyMeter
@onready var standard_meter: Panel = $StandardMeter
@onready var sci_fi_meter: Panel = $SciFiMeter

@onready var question: Label = $Questionaire/Margin/VBox/Question
@onready var answer_1: HBoxContainer = $Questionaire/Margin/VBox/Answer1
@onready var answer_2: HBoxContainer = $Questionaire/Margin/VBox/Answer2
@onready var answer_3: HBoxContainer = $Questionaire/Margin/VBox/Answer3


@onready var answer_1_label: Label = $Questionaire/Margin/VBox/Answer1/CheckBox/Label
@onready var answer_2_label: Label = $Questionaire/Margin/VBox/Answer2/CheckBox/Label
@onready var answer_3_label: Label = $Questionaire/Margin/VBox/Answer3/CheckBox/Label

@onready var check_1: CheckBox = $Questionaire/Margin/VBox/Answer1/CheckBox
@onready var check_2: CheckBox = $Questionaire/Margin/VBox/Answer2/CheckBox
@onready var check_3: CheckBox = $Questionaire/Margin/VBox/Answer3/CheckBox

@onready var continue_button: Button = $Questionaire/Margin/VBox/ContinueButton

@export var universal_questions : Array[TestQuestion]
@export var fantasy_questions : Array[TestQuestion]
@export var standard_questions : Array[TestQuestion]
@export var scifi_questions : Array[TestQuestion]

@export var questions : Array[TestQuestion]

@export var question_number : float = 1.0
@export var fantasy_answers : int = 0
@export var standard_answers : int = 0
@export var sci_fi_answers : int = 0

var major : StringName = &""
var minor : StringName = &""
var style : StringName = &""


func _ready() -> void:
	populate_question(load_question())


func load_question() -> TestQuestion:
	print("[%d/10]" % question_number)
	if question_number < 5.0: # Serve universal questions
		questions.append(pick_question(universal_questions))
	elif question_number < 10.0: # Serve weighted questions towards influence with a chance of universal ones
		if major == &"":
			major = &"fantasy" if (fantasy_answers / question_number) > (standard_answers / question_number) and (fantasy_answers / question_number) > (sci_fi_answers / question_number) else \
					&"standard" if (standard_answers / question_number) > (fantasy_answers / question_number) and (standard_answers / question_number) > (sci_fi_answers / question_number) else \
					&"scifi"
			fantasy_answers = 0
			standard_answers = 0
			sci_fi_answers = 0
		
		var uni_rand := randf()
		if uni_rand < 0.25:
			questions.append(pick_question(universal_questions))
		else:
			if major == &"fantasy":
				questions.append(pick_question(fantasy_questions))
			elif major == &"standard":
				questions.append(pick_question(standard_questions))
			elif major == &"scifi":
				questions.append(pick_question(scifi_questions))
	
	print(questions)
	
	return questions[-1]


func pick_question(question_pool: Array[TestQuestion]) -> TestQuestion:
	question_pool.shuffle()
	return question_pool.pop_at(randi_range(0, question_pool.size() - 1))


func populate_question(q: TestQuestion) -> void:
	question.text = q.question
	answer_1_label.text = q.fantasy_answer
	answer_2_label.text = q.standard_answer
	answer_3_label.text = q.scifi_answer


func _on_continue_button_pressed() -> void:
	if check_1.button_pressed:
		check_1.button_pressed = false
		fantasy_answers += 1
	elif check_2.button_pressed:
		check_2.button_pressed = false
		standard_answers += 1
	elif check_3.button_pressed:
		check_3.button_pressed = false
		sci_fi_answers += 1
	
	if question_number < 10:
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
	elif question_number == 10:
		answer_1.hide()
		answer_2.hide()
		answer_3.hide()
		
		question.text = "Start Game?"
		question.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		
		continue_button.disabled = false
		
		if minor == &"":
			minor = &"fantasy" if (fantasy_answers / question_number) > (standard_answers / question_number) and (fantasy_answers / question_number) > (sci_fi_answers / question_number) else \
					&"standard" if (standard_answers / question_number) > (fantasy_answers / question_number) and (standard_answers / question_number) > (sci_fi_answers / question_number) else \
					&"scifi"
	else:
		print("Major influence: %s" % major)
		print("Minor influence: %s" % minor)
		
		GameManager.start_game(major, minor, style)
		
		push_state.emit(StateStackMachine.STATES.GAME_SCREEN)
	
	question_number += 1.0


func _on_check_box_toggled(toggled_on: bool) -> void:
	continue_button.disabled = not toggled_on
