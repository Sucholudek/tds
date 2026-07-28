extends Area3D

var direction := Vector3.FORWARD
var speed := 22.0
var damage := 20.0
var pierce := 0

var _lifetime := 2.0
var _hit_enemies: Array = []


func setup(dir: Vector3, spd: float, dmg: float, pierce_count: int) -> void:
	direction = dir
	speed = spd
	damage = dmg
	pierce = pierce_count
	look_at(global_position + dir, Vector3.UP)


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	_lifetime -= delta
	if _lifetime <= 0.0:
		queue_free()
		return
	var half := GameManager.ARENA_HALF_SIZE
	if absf(global_position.x) > half.x + 10.0 or absf(global_position.z) > half.y + 10.0:
		queue_free()


func _on_body_entered(body) -> void:
	if not body.is_in_group("enemies"):
		return
	if _hit_enemies.has(body):
		return
	if body.has_method("take_damage"):
		body.take_damage(damage)
	_hit_enemies.append(body)
	if pierce <= 0:
		call_deferred("queue_free")
	else:
		pierce -= 1
