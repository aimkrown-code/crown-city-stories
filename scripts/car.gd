extends CharacterBody3D

const DRIVE_SPEED := 13.0
const REVERSE_SPEED := 6.0
var gravity := 9.8

func _ready() -> void:
	var chassis := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 0.75, 3.8)
	chassis.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.78, 0.12, 0.08)
	chassis.material_override = material
	chassis.position.y = 0.7
	add_child(chassis)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.2, 3.8)
	collision.shape = shape
	collision.position.y = 0.7
	add_child(collision)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 4.0, 8.5)
	camera.rotation_degrees.x = -18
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
		rotation.y -= steer * delta * 1.8 * sign(throttle)
	else:
		velocity.x = move_toward(velocity.x, 0.0, delta * 5.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 5.0)
	move_and_slide()
