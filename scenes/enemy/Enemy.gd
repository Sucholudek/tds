extends CharacterBody3D

signal died(enemy)

const XP_GEM_SCENE := preload("res://scenes/xp_gem/XPGem.tscn")

@export var base_speed := 3.2
@export var base_health := 30.0
@export var base_damage := 8.0
@export var xp_value := 3.0
@export var radius := 0.5
@export var contact_cooldown := 0.6
@export var color := Color(0.9, 0.2, 0.2)

var speed := 0.0
var health := 0.0
var damage := 0.0

var _player
var _cooldown_timer := 0.0

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	add_to_group("enemies")
	_player = get_tree().get_first_node_in_group("player")
	if health <= 0.0:
		configure("normal", 0.0)


## kind: "normal" | "fast" | "tank". difficulty: 0.0 (round start) .. 1.0 (round end).
func configure(kind: String, difficulty: float) -> void:
	match kind:
		"fast":
			base_speed = 5.2
			base_health = 16.0
			base_damage = 6.0
			xp_value = 3.0
			radius = 0.38
			color = Color(0.95, 0.85, 0.2)
		"tank":
			base_speed = 1.9
			base_health = 90.0
			base_damage = 14.0
			xp_value = 8.0
			radius = 0.75
			color = Color(0.55, 0.15, 0.65)
		_:
			base_speed = 3.2
			base_health = 30.0
			base_damage = 8.0
			xp_value = 3.0
			radius = 0.5
			color = Color(0.9, 0.2, 0.2)

	var scale_mult := 1.0 + difficulty * 1.5
	health = base_health * scale_mult
	damage = base_damage * (1.0 + difficulty * 0.6)
	speed = base_speed * (1.0 + difficulty * 0.2)

	if collision_shape and collision_shape.shape is CapsuleShape3D:
		(collision_shape.shape as CapsuleShape3D).radius = radius
		(collision_shape.shape as CapsuleShape3D).height = radius * 3.6
	mesh_instance.scale = Vector3.ONE * (radius / 0.5)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_instance.set_surface_override_material(0, mat)


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
		if not _player:
			return

	var to_player: Vector3 = _player.global_position - global_position
	to_player.y = 0.0
	var dir := to_player.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	velocity.y = 0.0
	move_and_slide()

	if to_player.length() > 0.1:
		look_at(global_position + dir, Vector3.UP)

	_cooldown_timer -= delta
	if _cooldown_timer <= 0.0 and to_player.length() < radius + 1.1:
		_player.take_damage(damage)
		_cooldown_timer = contact_cooldown


func take_damage(amount: float) -> void:
	if health <= 0.0 or not is_inside_tree():
		return
	health -= amount
	if health <= 0.0:
		_die()


func _die() -> void:
	if not is_inside_tree():
		return
	died.emit(self)
	GameManager.register_kill()
	var gem = XP_GEM_SCENE.instantiate()
	gem.position = global_position # gem is not parented yet; enemy_container has no transform, so local == global
	gem.value = xp_value
	get_parent().call_deferred("add_child", gem)
	queue_free()
