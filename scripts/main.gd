extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")

var player: CharacterBody3D
var car: CharacterBody3D
var active_car := false
var hud: CanvasLayer
var status_label: Label

func _ready() -> void:
	_setup_input()
	_build_world()
	_spawn_player()
	_spawn_car()
	_build_hud()
	_load_game()

func _setup_input() -> void:
	var actions = {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"run": [KEY_SHIFT], "jump": [KEY_SPACE]
	}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in actions[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)

func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.1
	add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.68, 0.72, 0.8)
	e.ambient_light_energy = 0.7
	env.environment = e
	add_child(env)
	_box("Terrain", Vector3(0, -0.3, 0), Vector3(110, 0.5, 110), Color(0.25, 0.43, 0.28))
	_box("Route nord-sud", Vector3(0, -0.02, 0), Vector3(12, 0.12, 100), Color(0.12, 0.13, 0.15))
	_box("Route est-ouest", Vector3(0, 0.01, 0), Vector3(100, 0.13, 12), Color(0.12, 0.13, 0.15))
	for i in range(-4, 5):
		_box("Ligne route", Vector3(0, 0.09, i * 10), Vector3(0.22, 0.025, 4), Color(0.9, 0.82, 0.52))
	for x in [-25, -16, 16, 25]:
		for z in [-25, -12, 12, 25]:
			var h := randf_range(7.0, 17.0)
			var w := randf_range(7.0, 10.0)
			var col := Color(randf_range(0.35, 0.65), randf_range(0.38, 0.62), randf_range(0.42, 0.68))
			_box("Immeuble", Vector3(x, h / 2.0, z), Vector3(w, h, w), col)
	for i in range(14):
		var pos := Vector3(randf_range(-43, 43), 0, randf_range(-43, 43))
		_box("Tronc", pos + Vector3(0, 1.4, 0), Vector3(0.6, 2.8, 0.6), Color(0.28, 0.2, 0.12))
		_box("Feuillage", pos + Vector3(0, 3.3, 0), Vector3(2.8, 2.8, 2.8), Color(0.12, 0.38, 0.18))

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Joueur"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(2, 1.2, 3)
	add_child(player)

func _spawn_car() -> void:
	car = CharacterBody3D.new()
	car.name = "Voiture"
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(4, 0.65, -5)
	add_child(car)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	status_label = Label.new()
	status_label.position = Vector2(18, 16)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.text = "CROWN CITY STORIES • À pied"
	hud.add_child(status_label)
	var info := Label.new()
	info.position = Vector2(18, 48)
	info.text = "WASD : bouger | Maj : courir | Espace : sauter"
	hud.add_child(info)
	var save_button := Button.new()
	save_button.text = "Sauvegarder"
	save_button.position = Vector2(18, 82)
	save_button.pressed.connect(_save_game)
	hud.add_child(save_button)
	var vehicle_button := Button.new()
	vehicle_button.text = "Entrer / Sortir"
	vehicle_button.position = Vector2(18, 126)
	vehicle_button.pressed.connect(_toggle_vehicle)
	hud.add_child(vehicle_button)
	_add_touch_button("▲", Vector2(-100, -190), "move_forward")
	_add_touch_button("▼", Vector2(-100, -85), "move_back")
	_add_touch_button("◀", Vector2(-205, -85), "move_left")
	_add_touch_button("▶", Vector2(-5, -85), "move_right")
	_add_touch_button("COURIR", Vector2(-245, -205), "run")
	_add_touch_button("SAUT", Vector2(-130, -300), "jump")

func _add_touch_button(caption: String, offset: Vector2, action: String) -> void:
	var button := TouchScreenButton.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(88, 76)
	button.shape = shape
	button.position = get_viewport().get_visible_rect().size + offset
	button.action = action
	hud.add_child(button)
	var label := Label.new()
	label.text = caption
	label.position = button.position - Vector2(35, 18)
	label.add_theme_font_size_override("font_size", 17)
	hud.add_child(label)

func _toggle_vehicle() -> void:
	if not active_car and player.global_position.distance_to(car.global_position) < 5.0:
		active_car = true
		player.visible = false
		player.set_physics_process(false)
		car.set_physics_process(true)
		car.get_node("Camera3D").current = true
		status_label.text = "CROWN CITY STORIES • En voiture"
	elif active_car:
		active_car = false
		player.global_position = car.global_position + Vector3(2, 0.5, 0)
		player.visible = true
		player.set_physics_process(true)
		player.get_node("CameraPivot/Camera3D").current = true
		car.set_physics_process(false)
		status_label.text = "CROWN CITY STORIES • À pied"

func _save_game() -> void:
	var data := {"player_position": [player.position.x, player.position.y, player.position.z], "car_position": [car.position.x, car.position.y, car.position.z]}
	var file := FileAccess.open("user://savegame.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	status_label.text = "Sauvegarde effectuée"

func _load_game() -> void:
	if not FileAccess.file_exists("user://savegame.json"):
		return
	var file := FileAccess.open("user://savegame.json", FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		var p = parsed.get("player_position", [])
		var c = parsed.get("car_position", [])
		if p.size() == 3:
			player.position = Vector3(p[0], p[1], p[2])
		if c.size() == 3:
			car.position = Vector3(c[0], c[1], c[2])
