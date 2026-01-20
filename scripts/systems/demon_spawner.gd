extends Node

@export var demon_scene: PackedScene
var spawn_container: Node2D

func _ready():
	GameManager.night_started.connect(_on_night_started)

func initialize(container: Node2D):
	spawn_container = container

func _on_night_started():
	var demon_count = _calculate_demon_count()
	for i in range(demon_count):
		_spawn_demon()

func _calculate_demon_count() -> int:
	"""Calcule le nombre de démons selon la colère"""
	var wrath = ResourceManager.demon_wrath
	return int(wrath / 10.0)
	
func _spawn_demon() -> Node:
	"""Crée un démon à une position aléatoire autour du village"""
	if not demon_scene:
		push_error("Demon scene not assigned!")
		return null
	var demon = demon_scene.instantiate()
	var angle = randf() * TAU 
	var distance = 500.0  
	var spawn_pos = Vector2(cos(angle), sin(angle)) * distance
	demon.global_position = spawn_pos
	demon.target_position = Vector2.ZERO  # Cible le centre
	spawn_container.add_child(demon)	
	return demon
