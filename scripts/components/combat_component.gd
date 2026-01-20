extends Node
class_name CombatComponent

var entity: CharacterBody2D
var detection_area: Area2D 

var max_hp: int = 100
var current_hp: int = 100
var attack: int = 10
var defense: int = 0
var attack_range: float = 50.0
var attack_speed: float = 1.0
var chase_speed: float = 80.0  # ← NOUVEAU : Vitesse de poursuite

var current_target: Node = null
var attack_timer: float = 0.0
var is_attacking: bool = false

signal hp_changed(new_hp, max_hp)
signal died
signal target_acquired(target)
signal target_lost

func _ready():
	current_hp = max_hp

func _process(delta):
	if current_hp <= 0:
		return
	if is_attacking and current_target:
		_chase_target()
	if is_attacking:
		attack_timer += delta
		if attack_timer >= 1.0 / attack_speed:
			_perform_attack()
			attack_timer = 0.0
	_validate_target()

func _chase_target():
	"""Se rapproche de la cible si trop loin"""
	if not is_instance_valid(current_target):
		return
	var distance = entity.global_position.distance_to(current_target.global_position)
	if distance > attack_range * 0.8:
		var direction = (current_target.global_position - entity.global_position).normalized()
		entity.velocity = direction * chase_speed
		entity.move_and_slide()
	else:
		entity.velocity = Vector2.ZERO

func _validate_target():
	"""Vérifie si la cible actuelle est toujours valide"""
	if current_target == null:
		is_attacking = false
		return
	if not is_instance_valid(current_target) or \
	   entity.global_position.distance_to(current_target.global_position) > attack_range * 3.0:
		lose_target()

func set_target(target: Node):
	"""Définit une nouvelle cible"""
	if target == current_target:
		return
	current_target = target
	is_attacking = true
	attack_timer = 0.0
	emit_signal("target_acquired", target)

func lose_target():
	"""Perd la cible actuelle"""
	current_target = null
	is_attacking = false
	entity.velocity = Vector2.ZERO
	emit_signal("target_lost")

func _perform_attack():
	"""Effectue une attaque sur la cible"""
	if current_target == null:
		return
	if not is_instance_valid(current_target):
		lose_target()
		return
	var distance = entity.global_position.distance_to(current_target.global_position)
	if distance > attack_range:
		return
	if current_target.has_method("take_damage"):
		current_target.take_damage(attack)

func take_damage(amount: int):
	"""Reçoit des dégâts"""
	var actual_damage = max(1, amount - defense)
	current_hp -= actual_damage
	emit_signal("hp_changed", current_hp, max_hp)
	if current_hp <= 0:
		die()

func die():
	"""Mort de l'entité"""
	emit_signal("died")

func get_hp_percentage() -> float:
	return float(current_hp) / float(max_hp)
