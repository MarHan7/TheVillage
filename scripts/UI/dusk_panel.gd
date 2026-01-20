# DuskPanel.gd
# Panneau de sélection des sacrifices au crépuscule

extends Panel

@onready var villagers_list: VBoxContainer = $VBox/Scroll/VillagersList
@onready var sacrifice_value_label: Label = $VBox/SacrificeValue
@onready var confirm_button: Button = $VBox/ConfirmButton

var selected_victims: Array = []

func _ready():
	print("✅ DuskPanel _ready() appelé")
	
	# ✅ VÉRIFICATION : Le conteneur existe-t-il ?
	if villagers_list:
		print("✅ villagers_list trouvé : ", villagers_list.get_path())
	else:
		print("❌ villagers_list EST NULL ! Chemin incorrect dans @onready")
	
	if confirm_button:
		print("✅ confirm_button trouvé")
		confirm_button.pressed.connect(_on_confirm)
	else:
		print("❌ confirm_button EST NULL !")
	
	if sacrifice_value_label:
		print("✅ sacrifice_value_label trouvé")
	else:
		print("❌ sacrifice_value_label EST NULL !")
	
	visible = false
	GameManager.waiting_for_dusk_decisions.connect(_open_panel)
	print("✅ DuskPanel connecté au signal waiting_for_dusk_decisions")

func _open_panel():
	print("🎯 DuskPanel._open_panel() APPELÉ !")
	selected_victims.clear()
	_populate_villagers_list()
	visible = true
	print("🎯 DuskPanel.visible = ", visible)
	VillageManager.gather_villagers_at_center()

func _populate_villagers_list():
	"""Crée une ligne par villageois avec checkbox"""
	print("🔍 [DUSK] _populate_villagers_list() démarré")
	for child in villagers_list.get_children():
		child.queue_free()
	var villagers = VillageManager.get_all_villagers()
	print("🔍 [DUSK] Nombre de villageois récupérés : ", villagers.size())
	for v in villagers:
		print("🔍 [DUSK] Traitement villageois : ", v.name)
		if not v.has_node("Components/StatsComponent"):
			print("  ❌ [DUSK] Pas de StatsComponent")
			continue
		if not v.stats:
			print("  ❌ [DUSK] v.stats est null")
			continue
		print("  ✅ [DUSK] StatsComponent OK, nom : ", v.stats.villager_name)
		var hbox = HBoxContainer.new()
		var checkbox = CheckBox.new()
		checkbox.toggled.connect(_on_villager_toggled.bind(v))
		hbox.add_child(checkbox)
		print("  ✅ [DUSK] Checkbox créée")
		var info_label = Label.new()
		info_label.text = "%s (%s, %d ans) - Valeur: %d" % [
			v.stats.villager_name,
			"H" if v.stats.gender == v.stats.Gender.MALE else "F",
			v.stats.age,
			v.stats.get_sacrifice_value()
		]
		hbox.add_child(info_label)
		print("  ✅ [DUSK] Label créé : ", info_label.text)
		villagers_list.add_child(hbox)
		print("  ✅ [DUSK] HBox ajouté à villagers_list")
	print("🔍 [DUSK] _populate_villagers_list() terminé")
	print("🔍 [DUSK] Enfants dans villagers_list : ", villagers_list.get_child_count())

func _on_villager_toggled(is_checked: bool, villager: Node):
	"""Sélectionne/désélectionne un villageois pour le sacrifice"""
	if is_checked:
		selected_victims.append(villager)
	else:
		selected_victims.erase(villager)
	_update_sacrifice_value()

func _update_sacrifice_value():
	"""Met à jour la valeur totale des sacrifices"""
	var total = 0
	for v in selected_victims:
		if v.has_method("get_sacrifice_value"):
			total += v.get_sacrifice_value()
	sacrifice_value_label.text = "Valeur totale : %d" % total

func _on_confirm():
	"""Effectue les sacrifices et ferme le panneau"""
	for victim in selected_victims:
		if victim.has_method("get_sacrifice_value"):
			ResourceManager.add_sacrifice_value(victim.get_sacrifice_value())
		VillageManager.remove_villager(victim, "sacrifice")
	visible = false
	GameManager.confirm_dusk_decisions()
