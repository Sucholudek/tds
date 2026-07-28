extends Node3D

## Main menu with a rotating 3D scene as backdrop.

const ORBIT_SPEED := 0.12 # radians per second

@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/Camera3D
@onready var play_button: Button = $UILayer/Panel/VBoxContainer/PlayButton


func _ready() -> void:
	camera.look_at(Vector3.ZERO, Vector3.UP)
	play_button.pressed.connect(_on_play)
	play_button.grab_focus()


func _process(delta: float) -> void:
	camera_rig.rotation.y += ORBIT_SPEED * delta


func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/world/Arena.tscn")
