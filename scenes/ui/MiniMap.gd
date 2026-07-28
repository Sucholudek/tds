extends Control

## Top-down minimap: draws the arena bounds, enemies, and the player using
## raw world X/Z, so the map is rotated the same way the arena is in-world.

const ENEMY_DOT_RADIUS := 3.0
const PLAYER_DOT_RADIUS := 5.0

var _player


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.08, 0.75))
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.5), false, 2.0)

	var half := GameManager.ARENA_HALF_SIZE
	var yaw := GameManager.arena_yaw
	# Vector2.rotated() and Vector3.rotated(Vector3.UP, angle) use opposite
	# sign conventions for the same (x, z) pair, so negate the angle here to
	# match the arena's actual 3D rotation.
	var corners: PackedVector2Array = [
		Vector2(-half.x, -half.y).rotated(-yaw),
		Vector2(half.x, -half.y).rotated(-yaw),
		Vector2(half.x, half.y).rotated(-yaw),
		Vector2(-half.x, half.y).rotated(-yaw),
	]

	var min_pt := corners[0]
	var max_pt := corners[0]
	for c in corners:
		min_pt.x = minf(min_pt.x, c.x)
		min_pt.y = minf(min_pt.y, c.y)
		max_pt.x = maxf(max_pt.x, c.x)
		max_pt.y = maxf(max_pt.y, c.y)
	var extent := max_pt - min_pt
	var map_scale := minf(size.x / extent.x, size.y / extent.y)
	var draw_offset := (size - extent * map_scale) * 0.5
	var to_map := func(p: Vector2) -> Vector2:
		return draw_offset + (p - min_pt) * map_scale

	var boundary: PackedVector2Array = []
	for c in corners:
		boundary.append(to_map.call(c))
	draw_colored_polygon(boundary, Color(0.15, 0.19, 0.15, 0.9))
	var outline := boundary.duplicate()
	outline.append(boundary[0])
	draw_polyline(outline, Color(1, 1, 1, 0.65), 2.0)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var pos := Vector2(enemy.global_position.x, enemy.global_position.z)
		draw_circle(to_map.call(pos), ENEMY_DOT_RADIUS, enemy.color)

	if is_instance_valid(_player):
		var ppos := Vector2(_player.global_position.x, _player.global_position.z)
		var pt := to_map.call(ppos)
		draw_circle(pt, PLAYER_DOT_RADIUS, Color(0.25, 0.65, 1.0))
		draw_arc(pt, PLAYER_DOT_RADIUS + 1.5, 0, TAU, 16, Color(1, 1, 1, 0.8), 1.5)
