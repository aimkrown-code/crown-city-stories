extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
const SAVE_PATH := "user://krown_city_mada_save.json"

var player: CharacterBody3D
var car: CharacterBody3D
var active_car := false
var hud: CanvasLayer
var status_label: Label
var money_label: Label
var money := 25000
var day := 1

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
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.13, 0.30, 0.53)
	sky_material.sky_horizon_color = Color(0.65, 0.76, 0.86)
	sky_material.ground_bottom_color = Color(0.18, 0.20, 0.16)
	sky_material.ground_horizon_color = Color(0.58, 0.62, 0.55)
	e.sky.sky_material = sky_material
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.74, 0.78)
	e.ambient_light_energy = 0.75
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)

	# Prototype district inspired by Antananarivo: red earth, hills, rice plots and mixed buildings.
	_box("Sol rouge des Hautes Terres", Vector3(0, -0.45, 0), Vector3(150, 0.8, 150), Color(0.43, 0.25, 0.16))
	_box("Avenue principale", Vector3(0, -0.015, 0), Vector3(13, 0.12, 130), Color(0.13, 0.14, 0.15))
	_box("Rue transversale", Vector3(0, 0.0, 0), Vector3(130, 0.13, 11), Color(0.13, 0.14, 0.15))
	for i in range(-6, 7):
		_box("Marquage routier", Vector3(0, 0.075, i * 9), Vector3(0.18, 0.025, 3.8), Color(0.94, 0.82, 0.52))
	for z in [-45, -32, 32, 45]:
		_box("Trottoir", Vector3(7.8, 0.1, z), Vector3(2.0, 0.22, 14), Color(0.53, 0.49, 0.40))
		_box("Trottoir", Vector3(-7.8, 0.1, z), Vector3(2.0, 0.22, 14), Color(0.53, 0.49, 0.40))

	# Urban blocks: concrete houses and corrugated-roof market stalls.
	for x in [-28, -17, 17, 28]:
		for z in [-38, -22, 22, 38]:
			var h := randf_range(6.0, 15.0)
			var w := randf_range(7.0, 10.0)
			var palette := [Color(0.72, 0.57, 0.39), Color(0.68, 0.65, 0.54), Color(0.58, 0.43, 0.34), Color(0.76, 0.70, 0.57)]
			_box("Maison des Hautes Terres", Vector3(x, h / 2.0, z), Vector3(w, h, w), palette[randi() % palette.size()])
			_box("Toit", Vector3(x, h + 0.25, z), Vector3(w + 0.5, 0.5, w + 0.5), Color(0.25, 0.24, 0.22))
	for i in range(7):
		var x := -22.0 + i * 7.2
		_box("Etal de marché", Vector3(x, 1.2, 9), Vector3(4.5, 2.4, 3.2), Color(0.47, 0.25, 0.13))
		_box("Bâche de marché", Vector3(x, 2.55, 9), Vector3(4.8, 0.18, 3.5), [Color(0.68, 0.18, 0.12), Color(0.18, 0.38, 0.25), Color(0.78, 0.62, 0.24)][i % 3])

	# Hillside and terraced rice plots on the edge of the district.
	for i in range(5):
		var z := -52.0 + i * 9.0
		_box("Rizière en terrasse", Vector3(49, -0.05 + i * 0.35, z), Vector3(27, 0.18, 7.0), Color(0.24, 0.43 + i * 0.025, 0.25))
	for i in range(22):
		var pos := Vector3(randf_range(-65, 65), 0, randf_range(-65, 65))
		if abs(pos.x) < 11 or abs(pos.z) < 8:
			continue
		_tree(pos)

	_add_sign("ANTANANARIVO", Vector3(0, 3.1, -18))
	_add_sign("ANALAMANGA • MADAGASCAR", Vector3(0, 2.3, 18))

func _tree(pos: Vector3) -> void:
	_box("Tronc", pos + Vector3(0, 1.25, 0), Vector3(0.55, 2.5, 0.55), Color(0.28, 0.19, 0.12))
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.6
	mesh.height = 3.0
	crown.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, randf_range(0.28, 0.42), 0.17)
	crown.material_override = mat
	crown.position = pos + Vector3(0, 3.1, 0)
	add_child(crown)

func _add_sign(caption: String, pos: Vector3) -> void:
	var label := Label3D.new()
	label.text = caption
	label.position = pos
	label.font_size = 42
	label.modulate = Color(1.0, 0.91, 0.68)
	label.outline_size = 8
	add_child(label)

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
	mat.roughness = 0.92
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
	status_label.position = Vector2(18, 14)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.text = "KROWN CITY MADA • À pied"
	hud.add_child(status_label)
	money_label = Label.new()
	money_label.position = Vector2(18, 43)
	money_label.add_theme_font_size_override("font_size", 18)
	money_label.text = "Jour %d  •  %s Ar" % [day, _format_money(money)]
	hud.add_child(money_label)

	var save_button := Button.new()
	save_button.text = "Sauvegarder"
	save_button.position = Vector2(18, 78)
	save_button.size = Vector2(150, 42)
	save_button.pressed.connect(_save_game)
	hud.add_child(save_button)
	var vehicle_button := Button.new()
	vehicle_button.text = "Entrer / Sortir"
	vehicle_button.position = Vector2(18, 128)
	vehicle_button.size = Vector2(150, 42)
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
		status_label.text = "KROWN CITY MADA • En voiture"
	elif active_car:
		active_car = false
		player.global_position = car.global_position + Vector3(2, 0.5, 0)
		player.velocity = Vector3.ZERO
		player.visible = true
		player.set_physics_process(true)
		player.get_node("CameraPivot/Camera3D").current = true
		car.set_physics_process(false)
		status_label.text = "KROWN CITY MADA • À pied"

func _save_game() -> void:
	var data := {
		"player_position": [player.position.x, player.position.y, player.position.z],
		"car_position": [car.position.x, car.position.y, car.position.z],
		"money": money,
		"day": day
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		status_label.text = "Sauvegarde effectuée"
	else:
		status_label.text = "Erreur de sauvegarde"

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		var p = parsed.get("player_position", [])
		var c = parsed.get("car_position", [])
		if p.size() == 3:
			player.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
		if c.size() == 3:
			car.position = Vector3(float(c[0]), float(c[1]), float(c[2]))
		money = int(parsed.get("money", money))
		day = int(parsed.get("day", day))
		money_label.text = "Jour %d  •  %s Ar" % [day, _format_money(money)]

func _format_money(value: int) -> String:
	var s := str(value)
	var out := ""
	while s.length() > 3:
		out = " " + s.substr(s.length() - 3, 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out
