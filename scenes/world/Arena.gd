extends Node3D

const ENEMY_SCENE := preload("res://scenes/enemy/Enemy.tscn")

var _spawn_timer := 1.0

@onready var enemy_container: Node3D = $EnemyContainer
@onready var wall_container: Node3D = $WallContainer
@onready var player = $Player
@onready var hud = $UILayer/HUD
@onready var upgrade_menu = $UILayer/UpgradeMenu
@onready var end_screen = $UILayer/EndScreen
@onready var pause_menu = $UILayer/PauseMenu


func _ready() -> void:
	GameManager.arena_yaw = wall_container.rotation.y
	player.died.connect(_on_player_died)
	player.leveled_up.connect(_on_player_leveled_up)
	upgrade_menu.chosen.connect(_on_upgrade_chosen)
	pause_menu.resume_requested.connect(_on_pause_resume)
	pause_menu.restart_requested.connect(_on_pause_restart)
	pause_menu.main_menu_requested.connect(_on_pause_main_menu)
	GameManager.round_ended.connect(_on_round_ended)
	GameManager.start_round()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()


func _toggle_pause() -> void:
	if not GameManager.round_active:
		return
	if upgrade_menu.visible or end_screen.visible:
		return
	if pause_menu.visible:
		_on_pause_resume()
	else:
		pause_menu.open()
		get_tree().paused = true


func _on_pause_resume() -> void:
	pause_menu.close()
	get_tree().paused = false


func _on_pause_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_pause_main_menu() -> void:
	get_tree().paused = false
	GameManager.round_active = false
	get_tree().change_scene_to_file("res://scenes/menu/MainMenu.tscn")


func _process(delta: float) -> void:
	if not GameManager.round_active:
		return

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		var difficulty := GameManager.get_difficulty()
		_spawn_timer = lerpf(1.1, 0.22, difficulty)
		var max_enemies := int(lerpf(20.0, 80.0, difficulty))
		var burst := 1 + int(difficulty * 2.0)
		if enemy_container.get_child_count() < max_enemies:
			for i in range(burst):
				_spawn_enemy(difficulty)


func _spawn_enemy(difficulty: float) -> void:
	var angle := randf() * TAU
	var dist := randf_range(20.0, 28.0)
	var offset := Vector3(cos(angle), 0.0, sin(angle)) * dist
	var world_pos: Vector3 = player.global_position + offset

	# The arena (walls/floor/obstacles) may be rotated in the editor, so clamp
	# in the arena's local space, not world axes, then rotate back.
	var arena_yaw := wall_container.rotation.y
	var local_pos := world_pos.rotated(Vector3.UP, -arena_yaw)
	var half := GameManager.ARENA_HALF_SIZE
	local_pos.x = clampf(local_pos.x, -half.x + 2.0, half.x - 2.0)
	local_pos.z = clampf(local_pos.z, -half.y + 2.0, half.y - 2.0)
	var pos := local_pos.rotated(Vector3.UP, arena_yaw)
	pos.y = 0.0

	var enemy = ENEMY_SCENE.instantiate()
	enemy_container.add_child(enemy)
	enemy.global_position = pos
	enemy.configure(_pick_kind(difficulty), difficulty)


func _pick_kind(difficulty: float) -> String:
	var r := randf()
	if difficulty < 0.15:
		return "normal"
	elif difficulty < 0.5:
		return "fast" if r < 0.3 else "normal"
	else:
		if r < 0.5:
			return "normal"
		elif r < 0.8:
			return "fast"
		else:
			return "tank"


func _on_player_died() -> void:
	GameManager.end_round(false)


func _on_round_ended(won: bool) -> void:
	get_tree().paused = true
	end_screen.show_result(won, GameManager.kills, player.level)


func _on_player_leveled_up(choices: Array) -> void:
	get_tree().paused = true
	upgrade_menu.open(choices)


func _on_upgrade_chosen(upgrade_id: String) -> void:
	player.apply_upgrade(upgrade_id)
	get_tree().paused = false
