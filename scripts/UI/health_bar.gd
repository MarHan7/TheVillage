extends Control
class_name HealthBar

@onready var background: ColorRect = $Background
@onready var fill_bar: ColorRect = $FillBar

var max_width: float
var bar_height: float

func _ready():
	max_width = background.size.x
	bar_height = background.size.y
	pivot_offset = Vector2(max_width / 2, bar_height / 2)
	visible = true   

func update_health(current_hp: int, max_hp: int):
	var percentage = clamp(float(current_hp) / float(max_hp), 0.0, 1.0)
	fill_bar.size.x = max_width * percentage
	if percentage > 0.6:
		fill_bar.color = Color(0.2, 0.8, 0.2)
	elif percentage > 0.3:
		fill_bar.color = Color(0.9, 0.7, 0.2)
	else:
		fill_bar.color = Color(0.8, 0.2, 0.2)
	visible = current_hp < max_hp
