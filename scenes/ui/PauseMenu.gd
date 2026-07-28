extends Control

signal resume_requested
signal restart_requested
signal main_menu_requested

@onready var resume_button: Button = $Panel/VBoxContainer/ResumeButton
@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $Panel/VBoxContainer/MainMenuButton


func _ready() -> void:
	visible = false
	resume_button.pressed.connect(func(): resume_requested.emit())
	restart_button.pressed.connect(func(): restart_requested.emit())
	main_menu_button.pressed.connect(func(): main_menu_requested.emit())


func open() -> void:
	visible = true
	resume_button.grab_focus()


func close() -> void:
	visible = false
