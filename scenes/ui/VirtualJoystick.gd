extends Control

## Fixed-position on-screen joystick, shown only on touch devices.
## Player.gd reads `output` (Vector2, magnitude 0..1) to drive movement.

@export var radius := 70.0
@export var knob_radius := 32.0

var output := Vector2.ZERO

var _touch_index := -1
var _knob_offset := Vector2.ZERO


func _ready() -> void:
	add_to_group("virtual_joystick")
	visible = DisplayServer.is_touchscreen_available()
	set_process_input(visible)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var local: Vector2 = get_global_transform().affine_inverse() * event.position
		if event.pressed:
			if _touch_index == -1 and local.distance_to(size / 2.0) <= radius:
				_touch_index = event.index
				_update_from_local(local)
		elif event.index == _touch_index:
			_touch_index = -1
			_knob_offset = Vector2.ZERO
			output = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == _touch_index:
			var local: Vector2 = get_global_transform().affine_inverse() * event.position
			_update_from_local(local)


func _update_from_local(local_pos: Vector2) -> void:
	var center := size / 2.0
	var delta := local_pos - center
	var dist := minf(delta.length(), radius)
	var dir := delta.normalized() if delta.length() > 0.001 else Vector2.ZERO
	_knob_offset = dir * dist
	output = dir * (dist / radius)
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, radius, Color(1, 1, 1, 0.15))
	draw_arc(center, radius, 0, TAU, 48, Color(1, 1, 1, 0.4), 3.0)
	draw_circle(center + _knob_offset, knob_radius, Color(1, 1, 1, 0.55))
