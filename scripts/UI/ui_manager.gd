extends CanvasLayer

# === RÉFÉRENCES HUD ===
@onready var day_label: Label = $HUD/TopBar/Margin/HBox/DayInfo/DayLabel
@onready var phase_label: Label = $HUD/TopBar/Margin/HBox/DayInfo/PhaseLabel
@onready var gold_label: Label = $HUD/TopBar/Margin/HBox/Resources/GoldLabel
@onready var food_label: Label = $HUD/TopBar/Margin/HBox/Resources/FoodLabel
@onready var demon_bar: ProgressBar = $HUD/TopBar/Margin/HBox/DemonBar/DemonProgressBar

# === RÉFÉRENCES SIDE PANEL ===
@onready var side_panel: Panel = $HUD/SidePanel
@onready var panel_title: Label = $HUD/SidePanel/Margin/VBox/Header/TitleLabel
@onready var panel_content: VBoxContainer = $HUD/SidePanel/Margin/VBox/ContentContainer
@onready var close_button: Button = $HUD/SidePanel/Margin/VBox/Header/CloseButton

var current_selected_villager: Node = null

func _ready():
	side_panel.visible = false
	GameManager.phase_changed.connect(_on_phase_changed)
	GameManager.day_started.connect(_on_day_started)
	ResourceManager.resource_changed.connect(_on_resource_changed)
	ResourceManager.demon_wrath_changed.connect(_on_demon_wrath_changed)
	close_button.pressed.connect(_close_side_panel)
	_update_hud()
	await get_tree().create_timer(2.0).timeout
	
func _update_hud():
	"""Met à jour tous les éléments du HUD"""
	day_label.text = "Jour %d" % GameManager.current_day
	phase_label.text = _get_phase_name(GameManager.current_phase)
	gold_label.text = str(ResourceManager.gold)
	food_label.text = str(ResourceManager.food)
	demon_bar.value = ResourceManager.demon_wrath
	
func _get_phase_name(phase: int) -> String:
	"""Retourne le nom de la phase"""
	match phase:
		GameManager.Phase.DAWN:
			return "AUBE"
		GameManager.Phase.DAY:
			return "JOURNÉE"
		GameManager.Phase.DUSK:
			return "CRÉPUSCULE"
		GameManager.Phase.NIGHT:
			return "NUIT"
	return "???"
	
func _on_day_started(day_number):
	_update_hud()

func _on_phase_changed(new_phase):
	_update_hud()

func _on_resource_changed(resource_name, new_value):
	_update_hud()

func _on_demon_wrath_changed(new_value):
	demon_bar.value = new_value
	
func show_villager_info(villager: Node):
	"""Affiche les informations d'un villageois"""
	current_selected_villager = villager
	for child in panel_content.get_children():
		child.queue_free()
	if not villager.has_node("Components/StatsComponent") or \
	   not villager.has_node("Components/RoleComponent") or \
	   not villager.has_node("Components/CombatComponent"):
		panel_title.text = "Erreur"
		_add_info_label("Erreur", "Composants manquants dans ce villageois")
		side_panel.visible = true
		print("❌ Composants manquants dans ", villager.name)
		print("   Has StatsComponent ? ", villager.has_node("Components/StatsComponent"))
		print("   Has RoleComponent ? ", villager.has_node("Components/RoleComponent"))
		print("   Has CombatComponent ? ", villager.has_node("Components/CombatComponent"))
		return
	var stats = villager.stats
	var role_comp = villager.role_comp
	var combat = villager.combat
	if not stats or not role_comp or not combat:
		panel_title.text = "Erreur"
		_add_info_label("Erreur", "Composants null")
		side_panel.visible = true
		print("❌ Composants null dans ", villager.name)
		print("   stats: ", stats)
		print("   role_comp: ", role_comp)
		print("   combat: ", combat)
		return
	panel_title.text = stats.villager_name
	_add_info_label("Sexe", "Homme" if stats.gender == stats.Gender.MALE else "Femme")
	_add_info_label("Âge", "%d ans (%s)" % [stats.age, stats.AgeStage.keys()[stats.age_stage]])
	_add_info_label("Rôle", role_comp.Role.keys()[role_comp.current_role])
	_add_info_label("Santé", "%d / %d" % [combat.current_hp, combat.max_hp])
	_add_info_label("Moral", "%d / 100" % stats.morale)
	if stats.gender == stats.Gender.FEMALE and stats.is_virgin:
		_add_info_label("Statut", "Vierge")
	_add_info_label("Valeur sacrifice", str(stats.get_sacrifice_value()))
	_add_info_label("Attaque", str(combat.attack))
	_add_info_label("Défense", str(combat.defense))
	side_panel.visible = true
	print("✅ SidePanel affiché pour ", stats.villager_name)
	
func _add_info_label(label_text: String, value: String):
	"""Ajoute une ligne d'information au panneau"""
	var hbox = HBoxContainer.new()
	
	var label = Label.new()
	label.text = label_text + ":"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var value_label = Label.new()
	value_label.text = value
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	
	hbox.add_child(label)
	hbox.add_child(value_label)
	panel_content.add_child(hbox)
	
func show_building_info(building: Node):
	"""Affiche les infos d'un bâtiment (pour plus tard)"""
	panel_title.text = "Bâtiment"
	# TODO: implémenter
	side_panel.visible = true

func _close_side_panel():
	"""Ferme le panneau latéral"""
	side_panel.visible = false
	current_selected_villager = null
