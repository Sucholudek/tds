extends Node

## Global round/game state. Autoloaded as "GameManager".

signal round_time_updated(time_left: float)
signal round_ended(won: bool)
signal kills_updated(kills: int)

const ROUND_DURATION := 300.0 # 5 minutes
const ARENA_HALF_SIZE := Vector2(40.0, 30.0) # half-extents of the playable arena, meters (x, z)

var time_left := ROUND_DURATION
var round_active := false
var kills := 0
var arena_yaw := 0.0 # Y rotation of the arena's wall/floor container, radians

func start_round() -> void:
	time_left = ROUND_DURATION
	kills = 0
	round_active = true
	round_time_updated.emit(time_left)
	kills_updated.emit(kills)

func _process(delta: float) -> void:
	if not round_active:
		return
	time_left = max(0.0, time_left - delta)
	round_time_updated.emit(time_left)
	if time_left <= 0.0:
		end_round(true)

func end_round(won: bool) -> void:
	if not round_active:
		return
	round_active = false
	round_ended.emit(won)

func register_kill() -> void:
	kills += 1
	kills_updated.emit(kills)

## 0.0 at round start, 1.0 at round end. Used to scale enemy spawns/stats over time.
func get_difficulty() -> float:
	return clamp(1.0 - (time_left / ROUND_DURATION), 0.0, 1.0)

func format_time(t: float) -> String:
	var total := int(ceil(t))
	var m := total / 60
	var s := total % 60
	return "%d:%02d" % [m, s]
