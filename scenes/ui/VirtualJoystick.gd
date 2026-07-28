extends Control

## Floating joystick for touch devices: appears wherever the finger taps
## down and tracks drag relative to that point.
## Player.gd reads `output` (Vector2, magnitude 0..1) to drive movement.

@export var radius := 70.0
@export var knob_radius := 32.0

var output := Vector2.ZERO

var _touch_index := -1
var _center := Vector2.ZERO
var _knob_offset := Vector2.ZERO


func _ready() -> void:
	add_to_group("virtual_joystick")
	visible = false
	set_process_input(DisplayServer.is_touchscreen_available())


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var local: Vector2 = get_global_transform().affine_inverse() * event.position
		if event.pressed:
			if _touch_index == -1:
				_touch_index = event.index
				_center = local
				_knob_offset = Vector2.ZERO
				output = Vector2.ZERO
				visible = true
				queue_redraw()
		elif event.index == _touch_index:
			_touch_index = -1
			_knob_offset = Vector2.ZERO
			output = Vector2.ZERO
			visible = false
			queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == _touch_index:
			var local: Vector2 = get_global_transform().affine_inverse() * event.position
			_update_from_local(local)


func _update_from_local(local_pos: Vector2) -> void:
	var delta := local_pos - _center
	var dist := minf(delta.length(), radius)
	var dir := delta.normalized() if delta.length() > 0.001 else Vector2.ZERO
	_knob_offset = dir * dist
	output = dir * (dist / radius)
	queue_redraw()


func _draw() -> void:
	draw_circle(_center, radius, Color(1, 1, 1, 0.15))
	draw_arc(_center, radius, 0, TAU, 48, Color(1, 1, 1, 0.4), 3.0)
	draw_circle(_center + _knob_offset, knob_radius, Color(1, 1, 1, 0.55))
