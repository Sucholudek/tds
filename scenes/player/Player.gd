extends CharacterBody3D

signal died
signal xp_changed(xp: float, xp_to_level: float, level: int)
signal health_changed(health: float, max_health: float)
signal leveled_up(choices: Array)

const BULLET_SCENE := preload("res://scenes/bullet/Bullet.tscn")

@export var speed := 7.0
@export var max_health := 100.0
@export var pickup_range := 4.0
@export var fire_rate := 0.5 # seconds between shots
@export var bullet_damage := 20.0
@export var bullet_speed := 22.0
@export var projectile_count := 1
@export var pierce := 0

var health := max_health
var level := 1
var xp := 0.0
var xp_to_level := 10.0

var _fire_timer := 0.0
var _facing := Vector3.FORWARD
var _joystick

@onready var pickup_area: Area3D = $PickupArea
@onready var pickup_shape: CollisionShape3D = $PickupArea/CollisionShape3D
@onready var mesh_root: Node3D = $MeshRoot
@onready var camera: Camera3D = $Camera3D


func _ready() -> void:
	add_to_group("player")
	health = max_health
	(pickup_shape.shape as SphereShape3D).radius = pickup_range
	pickup_area.area_entered.connect(_on_pickup_area_entered)
	health_changed.emit(health, max_health)
	xp_changed.emit(xp, xp_to_level, level)

	camera.position = Vector3(0.0, 16.0, 11.0)
	camera.look_at(global_position, Vector3.UP)


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return

	if not is_instance_valid(_joystick):
		_joystick = get_tree().get_first_node_in_group("virtual_joystick")

	var input_vector := Vector3.ZERO
	if _joystick and _joystick.visible and _joystick.output.length() > 0.05:
		input_vector.x = _joystick.output.x
		input_vector.z = _joystick.output.y
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		input_vector = _get_mouse_follow_vector()
	else:
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			input_vector.z -= 1
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			input_vector.z += 1
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			input_vector.x -= 1
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			input_vector.x += 1
		input_vector = input_vector.normalized()

	velocity.x = input_vector.x * speed
	velocity.z = input_vector.z * speed
	velocity.y = 0.0
	if input_vector.length() > 0.0:
		_facing = input_vector
		mesh_root.look_at(mesh_root.global_position + _facing, Vector3.UP)
	move_and_slide()

	_fire_timer -= delta
	if _fire_timer <= 0.0:
		var target = _find_nearest_enemy()
		if target:
			_shoot(target)
			_fire_timer = fire_rate


## Direction (magnitude 0..1) from the player toward the mouse cursor's
## position on the ground plane, with a soft stop near the cursor.
func _get_mouse_follow_vector() -> Vector3:
	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)
	if absf(ray_dir.y) < 0.0001:
		return Vector3.ZERO
	var t := -ray_origin.y / ray_dir.y
	if t < 0.0:
		return Vector3.ZERO
	var target := ray_origin + ray_dir * t

	var to_target: Vector3 = target - global_position
	to_target.y = 0.0
	var dist := to_target.length()
	if dist < 0.05:
		return Vector3.ZERO
	var magnitude := clampf(dist / 1.5, 0.0, 1.0)
	return (to_target / dist) * magnitude


func _find_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var nearest_dist := INF
	for e in enemies:
		if not (e is Node3D):
			continue
		var d: float = global_position.distance_squared_to(e.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = e
	return nearest


func _shoot(target: Node3D) -> void:
	var to_target: Vector3 = target.global_position - global_position
	to_target.y = 0.0
	var base_dir := to_target.normalized()
	var spread := 0.0
	if projectile_count > 1:
		spread = deg_to_rad(10.0)
	var start_angle := -spread * float(projectile_count - 1) / 2.0
	for i in range(projectile_count):
		var angle := start_angle + spread * i
		var dir := base_dir.rotated(Vector3.UP, angle)
		var bullet = BULLET_SCENE.instantiate()
		get_parent().add_child(bullet)
		bullet.global_position = global_position + Vector3.UP * 1.0
		bullet.setup(dir, bullet_speed, bullet_damage, pierce)


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = max(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		died.emit()


func heal(amount: float) -> void:
	health = min(max_health, health + amount)
	health_changed.emit(health, max_health)


func add_xp(amount: float) -> void:
	xp += amount
	while xp >= xp_to_level:
		xp -= xp_to_level
		level += 1
		xp_to_level = roundi(xp_to_level * 1.25)
		_offer_level_up()
	xp_changed.emit(xp, xp_to_level, level)


func _offer_level_up() -> void:
	leveled_up.emit(_roll_upgrade_choices())


func _roll_upgrade_choices() -> Array:
	var pool := [
		{"id": "damage", "name": "Damage +25%", "desc": "Increase bullet damage."},
		{"id": "fire_rate", "name": "Fire Rate +20%", "desc": "Shoot more often."},
		{"id": "speed", "name": "Speed +15%", "desc": "Move faster."},
		{"id": "max_health", "name": "Health +20", "desc": "Increase max health and heal."},
		{"id": "pickup_range", "name": "Pickup Range +30%", "desc": "Attract XP from farther."},
		{"id": "projectile", "name": "Extra Projectile", "desc": "Fire an extra projectile."},
		{"id": "pierce", "name": "Pierce +1", "desc": "Bullets pierce one more enemy."},
	]
	pool.shuffle()
	return pool.slice(0, 3)


func apply_upgrade(upgrade_id: String) -> void:
	match upgrade_id:
		"damage":
			bullet_damage *= 1.25
		"fire_rate":
			fire_rate *= 0.8
		"speed":
			speed *= 1.15
		"max_health":
			max_health += 20.0
			heal(20.0)
		"pickup_range":
			pickup_range *= 1.3
			(pickup_shape.shape as SphereShape3D).radius = pickup_range
		"projectile":
			projectile_count += 1
		"pierce":
			pierce += 1


func _on_pickup_area_entered(area) -> void:
	if area.is_in_group("xp_gems") and area.has_method("collect"):
		area.collect(self)
