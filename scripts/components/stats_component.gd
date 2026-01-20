extends Node2D
class_name StatsComponent

var entity: Node

enum AgeStage { CHILD, YOUNG, ADULT, OLD }
enum Gender { MALE, FEMALE }

var villager_name: String = "Villageois"
var gender: Gender = Gender.MALE
var age: int = 18
var age_stage: AgeStage = AgeStage.YOUNG
var is_virgin: bool = false
var morale: int = 100

signal age_stage_changed(old_stage, new_stage)
signal morale_changed(new_morale)

func _ready():
	entity = get_parent()
	
## === SYSTÈME D'ÂGE ===

func initialize_age(starting_age: int):
	age = starting_age
	_update_age_stage()

func randomize_gender():
	gender = Gender.MALE if randf() > 0.5 else Gender.FEMALE
	
	if gender == Gender.FEMALE and age_stage == AgeStage.YOUNG:
		is_virgin = randf() > 0.7

func age_one_year():
	age += 1
	var old_stage = age_stage
	_update_age_stage()
	
	if old_stage != age_stage:
		emit_signal("age_stage_changed", old_stage, age_stage)
		
		if age_stage == AgeStage.ADULT and is_virgin:
			is_virgin = false

func _update_age_stage():
	if age < 12:
		age_stage = AgeStage.CHILD
	elif age < 21:
		age_stage = AgeStage.YOUNG
	elif age < 60:
		age_stage = AgeStage.ADULT
	else:
		age_stage = AgeStage.OLD
		

## === VALEUR DE SACRIFICE ===

func get_sacrifice_value() -> int:
	var value = 10
	
	match age_stage:
		AgeStage.CHILD:
			value = 50
		AgeStage.YOUNG:
			value = 30
			if gender == Gender.FEMALE and is_virgin:
				value = 100
		AgeStage.ADULT:
			value = 20
		AgeStage.OLD:
			value = 5
	
	return value

## === SYSTÈME DE MORAL ===

func modify_morale(amount: int):
	morale = clamp(morale + amount, 0, 100)
	emit_signal("morale_changed", morale)
