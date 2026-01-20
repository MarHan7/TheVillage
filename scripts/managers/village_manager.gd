extends Node

@export var villager_scene: PackedScene

var village_center: Vector2 = Vector2.ZERO
var villagers_container: Node2D

var male_names = ["Marin", "Pierre", "Tibor", "Alexi", "Axel", "Sylvain", "Norman", "Yves", "Jean-Marc", "Daniel"]
var female_names = ["Léa", "Ilona", "Pauline", "Gwendoline", "Aurélie", "Isabelle"]
var death_stats = {
	"combat": 0,
	"sacrifice": 0,
	"starvation": 0,
	"old_age": 0
}

signal villager_died(villager_name: String, cause: String)

func _ready():
	GameManager.day_started.connect(_on_day_started)
	
func initialize(container: Node2D):
	villagers_container = container

func spawn_villager(position: Vector2 = Vector2.ZERO, starting_age: int = -1) -> Node:
	"""Crée un nouveau villageois à la position donnée"""
	if not villager_scene:
		push_error("Villager scene not assigned!")
		return null
	var villager = villager_scene.instantiate()
	villagers_container.add_child(villager)
	villager.global_position = position
	await get_tree().process_frame 
	if not villager.stats:
		push_error("❌ Villageois spawné SANS StatsComponent !")
		return villager
	if villager.stats.gender == villager.stats.Gender.MALE:
		villager.stats.villager_name = male_names[randi() % male_names.size()]
	else:
		villager.stats.villager_name = female_names[randi() % female_names.size()]
	if starting_age >= 0:
		villager.stats.age = starting_age
		villager.stats._update_age_stage()
		villager._update_visual()
	print("✅ Villageois spawné : %s (%s, %d ans)" % 
		[villager.stats.villager_name,
		 "H" if villager.stats.gender == villager.stats.Gender.MALE else "F",
		 villager.stats.age])
	return villager
	
func get_all_villagers() -> Array:
	return get_tree().get_nodes_in_group("villagers")

func get_villager_count() -> int:
	return get_all_villagers().size()

func remove_villager(villager: Node, cause: String = "unknown"):
	"""Retire un villageois du village"""
	var name = "Inconnu"
	if villager.has_node("Components/StatsComponent") and villager.stats:
		name = villager.stats.villager_name
	else:
		name = villager.name	
	emit_signal("villager_died", name, cause)
	match cause:
		"combat":
			_on_combat_death(villager)
		"sacrifice":
			_on_sacrifice_death(villager)
		"starvation":
			_on_starvation_death(villager)
	villager.queue_free()
	if death_stats.has(cause):
		death_stats[cause] += 1
	else:
		death_stats[cause] = 1

func _on_combat_death(villager: Node):
	"""Effets spécifiques d'une mort au combat"""
	for v in get_all_villagers():
		v.morale -= 5

func _on_sacrifice_death(villager: Node):
	"""Effets spécifiques d'un sacrifice"""
	pass

func _on_starvation_death(villager: Node):
	"""Effets spécifiques de la famine"""
	for v in get_all_villagers():
		v.morale -= 10

func _on_day_started(day_number):
	pass 
	
func gather_villagers_at_center():
	"""Téléporte tous les villageois au centre"""
	var villagers = get_all_villagers()
	var count = villagers.size()
	var radius = 10.0 + (count * 5.0) 
	for i in range(count):
		var angle = (i * TAU) / count  
		var offset = Vector2(cos(angle), sin(angle)) * radius
		villagers[i].global_position = village_center + offset
		villagers[i].velocity = Vector2.ZERO 

func scatter_villagers():
	"""Disperse les villageois après la phase de décision"""
	var villagers = get_all_villagers()
	for v in villagers:
		v._set_random_target()
