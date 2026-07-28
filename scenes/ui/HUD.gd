extends Control

@onready var health_bar: ProgressBar = $HealthBar
@onready var xp_bar: ProgressBar = $XPBar
@onready var timer_label: Label = $TimerLabel
@onready var level_label: Label = $LevelLabel
@onready var kills_label: Label = $KillsLabel


func _ready() -> void:
	GameManager.round_time_updated.connect(_on_time_updated)
	GameManager.kills_updated.connect(_on_kills_updated)

	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_health_changed)
		player.xp_changed.connect(_on_xp_changed)
		_on_health_changed(player.health, player.max_health)
		_on_xp_changed(player.xp, player.xp_to_level, player.level)

	_on_time_updated(GameManager.time_left)
	_on_kills_updated(GameManager.kills)


func _on_time_updated(t: float) -> void:
	timer_label.text = GameManager.format_time(t)


func _on_kills_updated(k: int) -> void:
	kills_label.text = "Zabójstwa: %d" % k


func _on_health_changed(hp: float, max_hp: float) -> void:
	health_bar.max_value = max_hp
	health_bar.value = hp


func _on_xp_changed(xp: float, xp_to_level: float, level: int) -> void:
	xp_bar.max_value = xp_to_level
	xp_bar.value = xp
	level_label.text = "Poziom %d" % level
