extends Control

@onready var title_label: Label = $Panel/VBoxContainer/TitleLabel
@onready var stats_label: Label = $Panel/VBoxContainer/StatsLabel
@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton
@onready var main_menu_button: Button = $Panel/VBoxContainer/MainMenuButton
@onready var quit_button: Button = $Panel/VBoxContainer/QuitButton


func _ready() -> void:
	visible = false
	restart_button.pressed.connect(_on_restart)
	main_menu_button.pressed.connect(_on_main_menu)
	quit_button.pressed.connect(_on_quit)


func show_result(won: bool, kills: int, level: int) -> void:
	title_label.text = "You survived!" if won else "You died..."
	stats_label.text = "Kills: %d\nLevel reached: %d" % [kills, level]
	visible = true


func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu() -> void:
	get_tree().paused = false
	GameManager.round_active = false
	get_tree().change_scene_to_file("res://scenes/menu/MainMenu.tscn")


func _on_quit() -> void:
	get_tree().quit()
