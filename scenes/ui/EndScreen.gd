extends Control

@onready var title_label: Label = $Panel/VBoxContainer/TitleLabel
@onready var stats_label: Label = $Panel/VBoxContainer/StatsLabel
@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton
@onready var quit_button: Button = $Panel/VBoxContainer/QuitButton


func _ready() -> void:
	visible = false
	restart_button.pressed.connect(_on_restart)
	quit_button.pressed.connect(_on_quit)


func show_result(won: bool, kills: int, level: int) -> void:
	title_label.text = "Przetrwałeś rundę!" if won else "Zginąłeś..."
	stats_label.text = "Zabójstwa: %d\nOsiągnięty poziom: %d" % [kills, level]
	visible = true


func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_quit() -> void:
	get_tree().quit()
