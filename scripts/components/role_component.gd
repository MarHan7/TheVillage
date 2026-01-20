extends Node
class_name RoleComponent

var entity: Node
var combat: CombatComponent
var stats: StatsComponent

enum Role { CITIZEN, GATHERER, HUNTER, BUILDER, SOLDIER }

var current_role: Role = Role.CITIZEN
var can_fight: bool = false
var is_alert_active: bool = false

var role_experience: Dictionary = {
	Role.CITIZEN: 0,
	Role.GATHERER: 0,
	Role.HUNTER: 0,
	Role.BUILDER: 0,
	Role.SOLDIER: 0
}

var role_levels: Dictionary = {
	Role.CITIZEN: 1,
	Role.GATHERER: 1,
	Role.HUNTER: 1,
	Role.BUILDER: 1,
	Role.SOLDIER: 1
}

const XP_PER_LEVEL: int = 100
const MAX_LEVEL: int = 10

signal role_changed(old_role, new_role)
signal role_leveled_up(role, new_level)
signal experience_gained(role, amount, current_xp, needed_xp)

func _ready():
	entity = get_parent()

func initialize(combat_comp: CombatComponent, stats_comp: StatsComponent):
	combat = combat_comp
	stats = stats_comp
	

func set_role(new_role: Role):
	"""Change le rôle actif du villageois"""
	if new_role == current_role:
		return
	
	var old_role = current_role
	current_role = new_role
	
	# Met à jour les stats de combat avec les bonus du niveau
	_update_combat_stats()
	
	emit_signal("role_changed", old_role, new_role)
	print("%s change de rôle : %s → %s (Niveau %d)" % 
		[stats.villager_name, Role.keys()[old_role], Role.keys()[new_role], get_current_level()])

func get_current_role() -> Role:
	return current_role

func get_current_level() -> int:
	"""Retourne le niveau du rôle actuellement actif"""
	return role_levels[current_role]

func get_level_for_role(role: Role) -> int:
	"""Retourne le niveau d'un rôle spécifique"""
	return role_levels[role]

func get_xp_for_role(role: Role) -> int:
	"""Retourne l'XP d'un rôle spécifique"""
	return role_experience[role]
	
func add_experience(amount: int, specific_role: Role = current_role):
	"""Ajoute de l'XP au rôle spécifié (par défaut le rôle actuel)"""
	if role_levels[specific_role] >= MAX_LEVEL:
		return  # Niveau max atteint
	
	role_experience[specific_role] += amount
	
	var needed_xp = _get_xp_needed_for_next_level(specific_role)
	emit_signal("experience_gained", specific_role, amount, role_experience[specific_role], needed_xp)
	
	# Vérifier level up
	_check_level_up(specific_role)

func _check_level_up(role: Role):
	"""Vérifie si le rôle monte de niveau"""
	var current_level = role_levels[role]
	var current_xp = role_experience[role]
	var needed_xp = _get_xp_needed_for_next_level(role)
	
	while current_xp >= needed_xp and current_level < MAX_LEVEL:
		# Monte de niveau !
		current_level += 1
		current_xp -= needed_xp
		role_levels[role] = current_level
		role_experience[role] = current_xp
		
		emit_signal("role_leveled_up", role, current_level)
		print("🎉 %s monte au niveau %d en tant que %s !" % 
			[stats.villager_name, current_level, Role.keys()[role]])
		
		# Si c'est le rôle actuel, met à jour les stats
		if role == current_role:
			_update_combat_stats()
		
		# Recalcule l'XP nécessaire pour le prochain niveau
		needed_xp = _get_xp_needed_for_next_level(role)

func _get_xp_needed_for_next_level(role: Role) -> int:
	"""Calcule l'XP nécessaire pour le prochain niveau"""
	var current_level = role_levels[role]
	# Formule : chaque niveau nécessite plus d'XP (progression exponentielle)
	return XP_PER_LEVEL * current_level

func get_level_bonus_multiplier() -> float:
	"""Retourne le multiplicateur de bonus selon le niveau actuel"""
	var level = get_current_level()
	# 10% de bonus par niveau
	return 1.0 + (level - 1) * 0.1

## === STATS DE COMBAT PAR RÔLE ===

func _update_combat_stats():
	"""Configure les stats de combat selon le rôle ET le niveau"""
	if not combat:
		return
	
	var level_multiplier = get_level_bonus_multiplier()
	
	# Stats de base par rôle
	match current_role:
		Role.SOLDIER:
			combat.max_hp = int(150 * level_multiplier)
			combat.attack = int(20 * level_multiplier)
			combat.defense = int(5 * level_multiplier)
			combat.attack_range = 50.0
			combat.attack_speed = 1.0 + (get_current_level() - 1) * 0.05  # +5% par niveau
			combat.chase_speed = 80.0
			can_fight = true
		
		Role.HUNTER:
			combat.max_hp = int(100 * level_multiplier)
			combat.attack = int(15 * level_multiplier)
			combat.defense = int(2 * level_multiplier)
			combat.attack_range = 80.0 + (get_current_level() - 1) * 5.0  # +5 portée/niveau
			combat.attack_speed = 0.8 + (get_current_level() - 1) * 0.05
			combat.chase_speed = 70.0
			can_fight = false
		
		Role.BUILDER:
			combat.max_hp = int(110 * level_multiplier)
			combat.attack = int(12 * level_multiplier)
			combat.defense = int(3 * level_multiplier)
			combat.attack_range = 40.0
			combat.attack_speed = 0.9
			combat.chase_speed = 60.0
			can_fight = false
		
		Role.GATHERER:
			combat.max_hp = int(80 * level_multiplier)
			combat.attack = int(8 * level_multiplier)
			combat.defense = int(1 * level_multiplier)
			combat.attack_range = 30.0
			combat.attack_speed = 0.7
			combat.chase_speed = 50.0 + (get_current_level() - 1) * 2.0  # Plus rapide avec XP
			can_fight = false
		
		Role.CITIZEN:
			combat.max_hp = int(70 * level_multiplier)
			combat.attack = int(5 * level_multiplier)
			combat.defense = 0
			combat.attack_range = 25.0
			combat.attack_speed = 0.6
			combat.chase_speed = 40.0
			can_fight = false
	
	# Restaure les HP au max (important après level up !)
	combat.current_hp = combat.max_hp

## === SYSTÈME D'ALERTE ===

func activate_alert():
	"""Tous peuvent combattre, mais avec stats réduites"""
	if current_role != Role.SOLDIER:
		is_alert_active = true
		can_fight = true
		# Stats réduites de 50%
		combat.attack = int(combat.attack * 0.5)
		combat.defense = int(combat.defense * 0.5)
		combat.attack_speed *= 0.7

func deactivate_alert():
	"""Fin de l'alerte"""
	is_alert_active = false
	if current_role != Role.SOLDIER:
		can_fight = false
		_update_combat_stats()

func can_combat() -> bool:
	return can_fight or is_alert_active

## === GAIN D'XP AUTOMATIQUE (appelé à la fin de chaque jour) ===

func earn_daily_experience():
	"""Gagne de l'XP selon le rôle actuel à la fin de la journée"""
	var xp_amount = 0
	
	match current_role:
		Role.GATHERER:
			xp_amount = 10
		Role.HUNTER:
			xp_amount = 15
		Role.BUILDER:
			xp_amount = 20
		Role.SOLDIER:
			xp_amount = 5  # Gagne plus d'XP en tuant des démons
		Role.CITIZEN:
			xp_amount = 2
	
	add_experience(xp_amount, current_role)
