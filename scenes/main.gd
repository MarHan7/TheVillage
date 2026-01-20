extends Node2D

@onready var villagers_container = $VillageWorld/Villagers
@onready var demons_container = $VillageWorld/Demons

@export var villager_scene: PackedScene
@export var demon_scene: PackedScene
@export var number_of_villagers: int

func _ready():
	VillageManager.villager_scene = villager_scene
	VillageManager.initialize(villagers_container)
	DemonSpawner.demon_scene = demon_scene
	DemonSpawner.initialize(demons_container)
	_spawn_initial_villagers()
	
func _spawn_initial_villagers():
	for i in number_of_villagers:
		var pos = Vector2(
			randf_range(-100.0, 100.0),
			randf_range(-100.0, 100.0)
		)
		VillageManager.spawn_villager(pos)
