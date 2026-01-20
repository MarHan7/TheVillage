extends Camera2D

@export var zoom_min: float = 2.0
@export var zoom_max: float = 6.0
@export var zoom_speed: float = 0.3
@export var zoom_step: float = 0.5

@export var pan_speed: float = 400.0
@export var edge_pan_margin: float = 20.0
@export var edge_pan_speed: float = 300.0

@export var map_limits_enabled: bool = true
@export var map_min: Vector2 = Vector2(-1000, -1000)
@export var map_max: Vector2 = Vector2(1000, 1000)

var target_zoom: Vector2 = Vector2(3.0, 3.0)
var is_panning: bool = false
var last_mouse_position: Vector2 = Vector2.ZERO

func _ready():
	zoom = target_zoom

func _process(delta):
	_handle_keyboard_pan(delta)
	_handle_edge_pan(delta)
	_handle_mouse_pan()
	_smooth_zoom(delta)
	_apply_map_limits()

# === GESTION DU ZOOM ===
func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_in()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_out()
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			if event.pressed:
				is_panning = true
				last_mouse_position = event.position
			else:
				is_panning = false

func _zoom_in():
	"""Zoom avant"""
	target_zoom += Vector2(zoom_step, zoom_step)
	target_zoom = target_zoom.clamp(Vector2(zoom_min, zoom_min), Vector2(zoom_max, zoom_max))

func _zoom_out():
	"""Zoom arrière"""
	target_zoom -= Vector2(zoom_step, zoom_step)
	target_zoom = target_zoom.clamp(Vector2(zoom_min, zoom_min), Vector2(zoom_max, zoom_max))
	
func _smooth_zoom(delta):
	"""Applique le zoom progressivement"""
	zoom = zoom.lerp(target_zoom, zoom_speed * delta * 10)

# === DÉPLACEMENT CLAVIER ===
func _handle_keyboard_pan(delta):
	var direction = Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		direction.x += 1
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A):
		direction.x -= 1
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		direction.y += 1
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_W):
		direction.y -= 1
	if direction.length() > 0:
		direction = direction.normalized()
		position += direction * pan_speed * delta / zoom.x  # Ajuste selon le zoom

# === DÉPLACEMENT BORDS D'ÉCRAN ===
func _handle_edge_pan(delta):
	"""Déplacement automatique quand souris touche les bords"""
	var mouse_pos = get_viewport().get_mouse_position()
	var viewport_size = get_viewport_rect().size
	var direction = Vector2.ZERO
	if mouse_pos.x < edge_pan_margin:
		direction.x -= 1
	elif mouse_pos.x > viewport_size.x - edge_pan_margin:
		direction.x += 1
	if mouse_pos.y < edge_pan_margin:
		direction.y -= 1
	elif mouse_pos.y > viewport_size.y - edge_pan_margin:
		direction.y += 1
	if direction.length() > 0:
		direction = direction.normalized()
		position += direction * edge_pan_speed * delta / zoom.x

# === DÉPLACEMENT AVEC SOURIS ===
func _handle_mouse_pan():
	"""Déplacement avec clic molette maintenu"""
	if is_panning:
		var current_mouse_pos = get_viewport().get_mouse_position()
		var delta_mouse = last_mouse_position - current_mouse_pos
		position += delta_mouse / zoom.x  # Ajuste selon le zoom
		last_mouse_position = current_mouse_pos

# === LIMITES DE LA CARTE ===
func _apply_map_limits():
	"""Empêche la caméra de sortir des limites"""
	if map_limits_enabled:
		position.x = clamp(position.x, map_min.x, map_max.x)
		position.y = clamp(position.y, map_min.y, map_max.y)

func focus_on_position(target_position: Vector2, zoom_level: float = -1):
	"""Centre la caméra sur une position (utile pour focus sur villageois)"""
	position = target_position
	if zoom_level > 0:
		target_zoom = Vector2(zoom_level, zoom_level)

func reset_camera():
	"""Remet la caméra au centre"""
	position = Vector2.ZERO
	target_zoom = Vector2(3.0, 3.0)
