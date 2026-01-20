extends Node2D
class_name VillagerVisual

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var current_animation: String = ""

func update_appearance(age_stage: int, gender: int, role: int):
	"""Met à jour le sprite"""
	var animation_name = _get_animation_name(age_stage, gender, role)
	
	if animation_name != current_animation:
		sprite.play(animation_name)
		current_animation = animation_name

func _get_animation_name(age_stage: int, gender: int, role: int) -> String:
	"""Construit le nom de l'animation"""
	# Pour les soldats
	if role == 4:  # SOLDIER
		return "soldier_idle"	
	
	# Selon l'âge
	match age_stage:
		0: return "child_male_idle" if gender == 0 else "child_female_idle"
		1: return "young_male_idle" if gender == 0 else "young_female_idle"
		2: return "adult_male_idle" if gender == 0 else "adult_female_idle"
		3: return "old_male_idle" if gender == 0 else "old_female_idle"
	
	return "mayor_idle"
