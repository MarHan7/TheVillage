extends Node

signal resource_changed(resource_name, new_value)
signal demon_wrath_changed(new_value)
signal no_food_warning
signal demons_appeased

var gold: int = 100
var food: int = 50

var demon_wrath: int = 50

var food_consumption_per_villager: int = 1

func _ready():
	GameManager.day_started.connect(_on_day_started)
	GameManager.night_started.connect(_on_night_started)

# RESSOURCES SYSTEM METHODS
func add_resource(resource_name: String, amount: int):
	match resource_name:
		"gold":
			gold += amount
			emit_signal("resource_changed", "gold", gold)
		"food":
			food += amount
			emit_signal("resource_changed", "food", food)

func consume_resource(resource_name: String, amount: int) -> bool:
	"""Consomme une ressource. Retourne true si possible, false sinon"""
	if not has_enough(resource_name, amount):
		return false
	match resource_name:
		"gold":
			gold -= amount
			emit_signal("resource_changed", "gold", gold)
		"food":
			food -= amount
			emit_signal("resource_changed", "food", food)
	return true

func has_enough(resource_name: String, amount: int) -> bool:
	"""Vérifie si on a assez de ressources"""
	return get_resource(resource_name) >= amount
	
func get_resource(resource_name: String) -> int:
	"""Retourne la quantité d'une ressource"""
	match resource_name:
		"gold":
			return gold
		"food":
			return food
	return 0
	
# COLERE DES DÉMONS
func add_sacrifice_value(value: int):
	demon_wrath = clamp(demon_wrath - value, 0, 100)
	emit_signal("demon_wrath_changed", demon_wrath)
	if demon_wrath <= 0:
		emit_signal("demons_appeased")
	else:
		pass

func increase_demon_wrath(amount: int):
	demon_wrath = clamp(demon_wrath + amount, 0, 100)
	emit_signal("demon_wrath_changed", demon_wrath)

func get_attack_strength() -> int:
	"""Calcule la force de l'attaque en fonction de la satisfaction"""
	return int((100 - demon_wrath) / 10.0)
	
#CYCLE EVENTS
func _on_day_started(day_number):
	var villager_count = get_tree().get_nodes_in_group("villagers").size()
	var food_needed = villager_count * food_consumption_per_villager
	if not consume_resource("food", food_needed):
		emit_signal("no_food_warning")

func _on_night_started():
	increase_demon_wrath(10)
