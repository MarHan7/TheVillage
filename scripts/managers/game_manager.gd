extends Node

signal day_started(day_number)
signal dawn_started
signal dusk_started
signal night_started
signal phase_changed(new_phase)
signal waiting_for_dawn_decisions
signal waiting_for_dusk_decisions

enum Phase { DAWN, DAY, DUSK, NIGHT }

var is_paused: bool = false
var waiting_for_player_input: bool = false

var current_phase: Phase = Phase.DAY
var current_day: int = 1

var dawn_duration: float = 1.0
var day_duration: float = 8.0
var dusk_duration: float = 1.0
var night_duration: float = 8.0 

var phase_timer: float = 0.0

func _ready():
	emit_signal("day_started", current_day)

func _process(delta):
	if is_paused or waiting_for_player_input:
		return
	phase_timer += delta
	match current_phase:
		Phase.DAWN:
			if phase_timer >= day_duration:
				_start_day()
		Phase.DAY:
			if phase_timer >= day_duration:
				_start_dusk()
		Phase.DUSK:
			if phase_timer >= dusk_duration:
				_start_night()
		Phase.NIGHT:
			if phase_timer >= night_duration:
				_start_new_dawn()

func _start_new_dawn():
	current_day += 1
	current_phase = Phase.DAWN
	phase_timer = 0.0
	is_paused = true
	waiting_for_player_input = true
	emit_signal("day_started", current_day)
	emit_signal("dawn_started")
	emit_signal("phase_changed", Phase.DAWN)
	emit_signal("waiting_for_dawn_decisions")

func _start_day():
	current_phase = Phase.DAY
	phase_timer = 0.0
	emit_signal("phase_changed", Phase.DAY)

func _start_dusk():
	current_phase = Phase.DUSK
	phase_timer = 0.0
	is_paused = true  
	waiting_for_player_input = true
	emit_signal("dusk_started")
	emit_signal("phase_changed", Phase.DUSK)
	emit_signal("waiting_for_dusk_decisions")

func _start_night():
	current_phase = Phase.NIGHT
	phase_timer = 0.0
	emit_signal("night_started")
	emit_signal("phase_changed", Phase.NIGHT)

func confirm_dawn_decisions():
	"""Le joueur a fini d'assigner les rôles"""
	is_paused = false
	waiting_for_player_input = false

func confirm_dusk_decisions():
	"""Le joueur a fini les sacrifices"""
	is_paused = false
	waiting_for_player_input = false
