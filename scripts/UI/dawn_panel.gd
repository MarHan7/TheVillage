extends Panel

@onready var villagers_list: VBoxContainer = $VBox/Scroll/VillagersList
@onready var confirm_button: Button = $VBox/ConfirmButton

func _ready():
	confirm_button.pressed.connect(_on_confirm)
	visible = false
	if GameManager.waiting_for_dawn_decisions.is_connected(_open_panel):
		print("❌ Signal déjà connecté (bizarre)")
	GameManager.waiting_for_dawn_decisions.connect(_open_panel)

func _open_panel():
	print("🎯 DawnPanel._open_panel() APPELÉ !")
	_populate_villagers_list()
	visible = true
	print("🎯 DawnPanel.visible = ", visible)
	VillageManager.gather_villagers_at_center()

func _populate_villagers_list():
	"""Crée une ligne par villageois avec dropdown de rôle"""
	for child in villagers_list.get_children():
		child.queue_free()
	var villagers = VillageManager.get_all_villagers()
	for v in villagers:
		if not v.stats or not v.role_comp:
			continue
		var hbox = HBoxContainer.new()
		var name_label = Label.new()
		name_label.text = "%s (%s, %d ans)" % [
			v.stats.villager_name,
			"H" if v.stats.gender == v.stats.Gender.MALE else "F",
			v.stats.age
		]
		name_label.custom_minimum_size = Vector2(200, 0)
		hbox.add_child(name_label)
		var role_option = OptionButton.new()
		for role_name in v.role_comp.Role.keys():
			role_option.add_item(role_name)
		role_option.selected = v.role_comp.current_role
		role_option.item_selected.connect(_on_role_changed.bind(v))
		hbox.add_child(role_option)
		villagers_list.add_child(hbox)

func _on_role_changed(new_role_index: int, villager: Node):
	"""Change le rôle d'un villageois"""
	villager.set_role(new_role_index)

func _on_confirm():
	"""Valide et ferme le panneau"""
	visible = false
	GameManager.confirm_dawn_decisions()
