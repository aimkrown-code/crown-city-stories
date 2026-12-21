extends CharacterBody3D

const DRIVE_SPEED := 15.0
const REVERSE_SPEED := 7.0
var gravity := 9.8

func _ready() -> void:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.68, 0.12, 0.08)
	paint.metallic = 0.28
	paint.roughness = 0.32
	var chassis := MeshInstance3D.new()
	var chassis_mesh := BoxMesh.new()
	chassis_mesh.size = Vector3(2.0, 0.62, 3.8)
	chassis.mesh = chassis_mesh
	chassis.material_override = paint
	chassis.position.y = 0.72
	add_child(chassis)

	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.22, 0.29, 0.78)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.2
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.68, 1.75)
	cabin.mesh = cabin_mesh
	cabin.material_override = glass
	cabin.position = Vector3(0, 1.32, -0.15)
	add_child(cabin)

	var tire_material := StandardMaterial3D.new()
	tire_material.albedo_color = Color(0.045, 0.045, 0.05)
	for x in [-1.02, 1.02]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.material_override = tire_material
			wheel.position = Vector3(x, 0.42, z)
			wheel.rotation_degrees.z = 90
			add_child(wheel)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.35, 3.8)
	collision.shape = shape
	collision.position.y = 0.72
	add_child(collision)

	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 4.0, 8.5)
	camera.rotation_degrees.x = -18
	camera.fov = 76
	add_child(camera)
	camera.current = false
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var steer := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if abs(throttle) > 0.01:
		var speed := DRIVE_SPEED if throttle > 0 else REVERSE_SPEED
		velocity.x = -global_transform.basis.z.x * speed * sign(throttle)
		velocity.z = -global_transform.basis.z.z * speed * sign(throttle)
		rotation.y -= steer * delta * 1.55 * sign(throttle)
	else:
		velocity.x = move_toward(velocity.x, 0.0, delta * 6.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 6.0)
	move_and_slide()
