extends Area3D

var value := 3.0

var _t := randf() * TAU
var _base_y := 0.0

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	add_to_group("xp_gems")
	_base_y = mesh_instance.position.y


func _process(delta: float) -> void:
	_t += delta * 4.0
	mesh_instance.position.y = _base_y + sin(_t) * 0.15
	mesh_instance.rotate_y(delta * 2.5)


func collect(player) -> void:
	if player.has_method("add_xp"):
		player.add_xp(value)
	queue_free()
