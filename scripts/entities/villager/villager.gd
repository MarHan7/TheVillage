# Villager.gd
# Entité principale - Orchestre les composants

extends CharacterBody2D

## === COMPOSANTS ===
@onready var visual: VillagerVisual = $VillagerVisual
@onready var combat: CombatComponent = $Components/CombatComponent
@onready var stats: StatsComponent = $Components/StatsComponent
@onready var role_comp: RoleComponent = $Components/RoleComponent
@onready var detection_area: Area2D = $DetectionArea
@onready var health_bar = $UILayer/HealthBar

## === ÉTAT ===
var is_selected: bool = false
var target_position: Vector2 = Vector2.ZERO
var speed: float = 50.0

## === DEBUG ===
var debug_color_timer: float = 0.0
var is_flashing: bool = false

func _ready():
	add_to_group("villagers")
	# DEBUG : Vérifier que les composants existent
	if not stats or not role_comp or not combat:
		push_error("❌ Composants manquants dans %s !" % name)
		push_error("stats: %s, role: %s, combat: %s" % [stats, role_comp, combat])
		return
	_initialize_components()
	_update_visual()
	input_pickable = true
	GameManager.phase_changed.connect(_on_phase_changed)
	GameManager.day_started.connect(_on_day_started)

func _initialize_components():
	"""Initialise tous les composants"""
	stats.randomize_gender()
	stats.initialize_age(randi_range(18, 50))
	role_comp.initialize(combat, stats)
	role_comp.set_role(role_comp.Role.SOLDIER)
	combat.entity = self
	combat.detection_area = detection_area
	combat.died.connect(_on_combat_death)
	combat.hp_changed.connect(_on_hp_changed)
	detection_area.body_entered.connect(_on_enemy_detected)
	stats.age_stage_changed.connect(_on_age_stage_changed)
	role_comp.role_changed.connect(_on_role_changed)
	_set_random_target()

func _physics_process(delta):
	if GameManager.is_paused:
		velocity = Vector2.ZERO
		return
	if combat and combat.is_attacking:
		return
	var current_phase = GameManager.current_phase
	if current_phase == GameManager.Phase.DAY or current_phase == GameManager.Phase.NIGHT:
		_move_towards_target(delta)

func _process(delta):
	if is_flashing:
		debug_color_timer += delta
		if debug_color_timer >= 0.3:
			modulate = Color.WHITE if is_selected else Color(1, 1, 1)
			is_flashing = false
			debug_color_timer = 0.0

## === MOUVEMENT (temporaire, avant MovementComponent) ===
func _move_towards_target(delta):
	var direction = (target_position - global_position).normalized()
	if global_position.distance_to(target_position) < 10:
		_set_random_target()
		return
	velocity = direction * speed
	move_and_slide()

func _set_random_target():
	var random_offset = Vector2(randf_range(-200, 200), randf_range(-200, 200))
	target_position = global_position + random_offset

## === VISUELS ===
func _update_visual():
	"""Met à jour l'apparence visuelle"""
	visual.update_appearance(stats.age_stage, stats.gender, role_comp.current_role)

func _on_age_stage_changed(old_stage, new_stage):
	"""Réagit au changement de tranche d'âge"""
	_update_visual()

func _on_role_changed(old_role, new_role):
	"""Réagit au changement de rôle"""
	_update_visual()

## === COMBAT ===
func _on_enemy_detected(body):
	"""Détecte un ennemi"""
	if not body.is_in_group("demons"):
		return
	if not role_comp.can_combat():
		return
	if body.has_method("take_damage"):
		_flash_debug(Color.YELLOW)
		combat.set_target(body)

func take_damage(amount: int):
	"""Reçoit des dégâts"""
	if not combat or not is_instance_valid(combat):
		return
	_flash_debug(Color.RED)
	combat.take_damage(amount)

func _on_hp_changed(current_hp: int, max_hp: int):
	"""Met à jour la barre de vie"""
	health_bar.update_health(current_hp, max_hp)

func _on_combat_death():
	"""Mort au combat"""
	VillageManager.remove_villager(self, "combat")

## === PHASES ===
func _on_phase_changed(new_phase):
	match new_phase:
		GameManager.Phase.DAWN:
			velocity = Vector2.ZERO
		GameManager.Phase.DAY:
			pass
		GameManager.Phase.DUSK:
			velocity = Vector2.ZERO
		GameManager.Phase.NIGHT:
			pass

func _on_day_started(day_number):
	"""Nouveau jour"""
	stats.age_one_year()

## === SÉLECTION ===
func _input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_on_clicked()

func _on_clicked():
	for v in get_tree().get_nodes_in_group("villagers"):
		if v != self:
			v.deselect()
	select()
	UIManager.show_villager_info(self)

func select():
	is_selected = true
	modulate = Color(1.2, 1.2, 1.0)

func deselect():
	is_selected = false
	modulate = Color(1, 1, 1)

## === DEBUG ===
func _flash_debug(color: Color):
	modulate = color
	is_flashing = true
	debug_color_timer = 0.0

## === MÉTHODES PUBLIQUES (pour compatibilité avec l'UI) ===
func get_sacrifice_value() -> int:
	"""Retourne la valeur de sacrifice (délègue au StatsComponent)"""
	return stats.get_sacrifice_value()

func set_role(new_role: int):
	"""Change le rôle (délègue au RoleComponent)"""
	role_comp.set_role(new_role)
