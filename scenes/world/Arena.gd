extends Node3D

const ENEMY_SCENE := preload("res://scenes/enemy/Enemy.tscn")

var _spawn_timer := 1.0

@onready var enemy_container: Node3D = $EnemyContainer
@onready var player = $Player
@onready var hud = $UILayer/HUD
@onready var upgrade_menu = $UILayer/UpgradeMenu
@onready var end_screen = $UILayer/EndScreen


func _ready() -> void:
	player.died.connect(_on_player_died)
	player.leveled_up.connect(_on_player_leveled_up)
	upgrade_menu.chosen.connect(_on_upgrade_chosen)
	GameManager.round_ended.connect(_on_round_ended)
	GameManager.start_round()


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
	var pos: Vector3 = player.global_position + offset

	var half := GameManager.ARENA_HALF_SIZE
	pos.x = clampf(pos.x, -half.x + 2.0, half.x - 2.0)
	pos.z = clampf(pos.z, -half.y + 2.0, half.y - 2.0)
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
