extends CharacterBody2D

@onready var combat: CombatComponent = $CombatComponent
@onready var detection_area: Area2D = $DetectionArea
@onready var health_bar = $UILayer/HealthBar

enum DemonType { IMP, HELLHOUND, GREATER_DEMON }

var demon_type: DemonType = DemonType.IMP
var speed: float = 30.0

var target_position: Vector2 = Vector2.ZERO
var is_alive: bool = true

func _ready():
	add_to_group("demons")
	_setup_combat()

func _physics_process(delta):
	if not is_alive:
		return
	var direction = (target_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()

func die():
	"""Mort du démon"""
	is_alive = false
	queue_free()

func _setup_combat():
	combat.entity = self
	combat.detection_area = detection_area
	combat.max_hp = 50
	combat.attack = 15
	combat.attack_range = 40.0
	combat.current_hp = combat.max_hp
	
	combat.died.connect(_on_combat_death)
	combat.hp_changed.connect(_on_hp_changed)  #
	detection_area.body_entered.connect(_on_enemy_detected)

func _on_enemy_detected(body):
	if body.is_in_group("villagers"):
		combat.set_target(body)

func _on_combat_death():
	queue_free()

func take_damage(amount: int):
	combat.take_damage(amount)


func _on_hp_changed(current_hp: int, max_hp: int):
	health_bar.update_health(current_hp, max_hp)	
