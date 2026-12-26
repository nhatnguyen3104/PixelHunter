class_name EnemySpawner
extends Node
## Spawns what a SpawnConfig describes: waves, squads, elites and bosses.
## Enemies are added to the arena. All timing runs here, so it pauses with the
## game and disappears with the run.

signal enemy_killed(enemy: Enemy)
signal boss_spawned(boss: Enemy)

const ENEMY := preload("res://enemies/enemy.tscn")
## Summons and squads may go this far past the limit.
const SLACK := 10
## Hard cap for phone performance.
const ALIVE_CAP := 60

var elapsed := 0.0
var alive := 0

var _config: SpawnConfig
var _arena: Arena
var _player: Player
var _pending: Array[Dictionary] = []
var _cooldown := 1.0
var _squad_in := 0.0
var _elite_in := 0.0
var _boss_in := 0.0
var _boss_active := false
var _bosses_spawned := 0


func _ready() -> void:
	set_physics_process(false)


func setup(arena: Arena, player: Player, config: SpawnConfig) -> void:
	_arena = arena
	_player = player
	_config = config
	_squad_in = config.squad_interval
	_elite_in = config.elite_interval
	_boss_in = config.boss_time
	set_physics_process(true)


## Removes enemies, warnings and enemy shots without rewards, for good.
func stop_and_clear() -> void:
	set_physics_process(false)
	_config = null
	for entry in _pending:
		if is_instance_valid(entry.warning):
			entry.warning.queue_free()
	_pending.clear()
	for child in _arena.get_children():
		if child is Enemy or child is Projectile:
			child.queue_free()


func _physics_process(delta: float) -> void:
	if _player.health.is_depleted():
		return
	elapsed += delta
	_tick_pending(delta)
	_tick_boss(delta)
	if _boss_active and _config.boss_pauses_waves:
		return
	var minutes := elapsed / 60.0
	var limit := mini(_config.max_alive + int(_config.max_alive_per_minute * minutes), ALIVE_CAP)

	_elite_in -= delta
	if _config.elite and _config.elite_enemy and _elite_in <= 0.0:
		_elite_in = maxf(_config.elite_interval - _config.elite_interval_drop * minutes,
				_config.elite_min_interval)
		_queue(_config.elite_enemy, _config.elite)

	_squad_in -= delta
	if _squad_in <= 0.0:
		_squad_in = _config.squad_interval
		_queue_squad(limit)

	_cooldown -= delta
	if _cooldown <= 0.0 and alive < limit:
		_cooldown = lerpf(_config.start_interval, _config.end_interval,
				minf(elapsed / _config.ramp_seconds, 1.0))
		var data := _pick()
		if data:
			_queue(data)


func _tick_boss(delta: float) -> void:
	if not _config.boss or _boss_active:
		return
	if _bosses_spawned > 0 and _config.boss_repeat <= 0.0:
		return
	_boss_in -= delta
	if _boss_in <= 0.0:
		_boss_active = true
		_bosses_spawned += 1
		_queue(_config.boss)


func _pick() -> EnemyData:
	var choices: Array[EnemyData] = []
	var weights := PackedFloat32Array()
	for data in _config.roster:
		if elapsed >= data.unlock_time * _config.unlock_scale and data.spawn_weight > 0.0:
			choices.append(data)
			weights.append(data.spawn_weight)
	if choices.is_empty():
		return null
	return choices[RandomNumberGenerator.new().rand_weighted(weights)]


func _queue_squad(limit: int) -> void:
	var ready_squads: Array[SquadData] = []
	for squad in _config.squads:
		if elapsed >= squad.unlock_time:
			ready_squads.append(squad)
	if ready_squads.is_empty():
		return
	for data: EnemyData in (ready_squads.pick_random() as SquadData).members:
		if alive < limit + SLACK:
			_queue(data)


# Announces the spot first, so nothing appears on top of the player unseen.
func _queue(data: EnemyData, elite: EliteData = null) -> void:
	var is_boss := data == _config.boss
	var at := _arena.map.boss_spawn if is_boss else _spawn_point(data.body_radius + 2.0)
	var warning := Telegraph.new()
	warning.radius = data.body_radius + 4.0
	warning.duration = _config.warning_time
	warning.position = at
	_arena.add_child(warning)
	alive += 1
	_pending.append({"left": _config.warning_time, "data": data, "elite": elite,
			"at": at, "warning": warning})


func _tick_pending(delta: float) -> void:
	for i in range(_pending.size() - 1, -1, -1):
		var entry := _pending[i]
		entry.left -= delta
		if entry.left <= 0.0:
			_pending.remove_at(i)
			_spawn(entry.data, entry.at, entry.elite)


# `alive` has already been counted.
func _spawn(data: EnemyData, at: Vector2, elite: EliteData = null) -> void:
	var minutes := elapsed / 60.0
	var enemy: Enemy = ENEMY.instantiate()
	enemy.data = data
	enemy.elite = elite
	enemy.position = at
	enemy.target = _player
	if data == _config.boss:
		enemy.health_scale = 1.0 + _config.boss_health_growth * (_bosses_spawned - 1)
	else:
		enemy.health_scale = 1.0 + _config.health_per_minute * minutes
	enemy.damage_scale = 1.0 + _config.damage_per_minute * minutes
	enemy.speed_scale = minf(1.0 + _config.speed_per_minute * minutes, _config.max_speed_scale)
	enemy.died.connect(_on_enemy_died.bind(enemy))
	enemy.summon_requested.connect(_on_summon_requested)
	_arena.add_child(enemy)
	if data == _config.boss:
		boss_spawned.emit(enemy)


func _on_summon_requested(minion: EnemyData, at: Vector2) -> void:
	if not _config or alive >= ALIVE_CAP:
		return
	if not _arena.is_free(at, minion.body_radius):
		at = _spawn_point(minion.body_radius + 2.0)
	alive += 1
	_spawn(minion, at)


# A handcrafted point that is off screen and far enough. Failing that, the
# farthest point from the player.
func _spawn_point(radius: float) -> Vector2:
	var viewport := get_viewport()
	var on_screen := viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()
	var good: Array[Vector2] = []
	var farthest := Vector2.ZERO
	var farthest_distance := -1.0
	for point in _arena.map.enemy_spawns:
		var distance := point.distance_to(_player.position)
		if distance > farthest_distance:
			farthest = point
			farthest_distance = distance
		if distance >= _config.min_distance and not on_screen.has_point(point):
			good.append(point)
	var base: Vector2 = farthest if good.is_empty() else good.pick_random()
	# Spread arrivals that share a point.
	for attempt in 8:
		var point := base + Vector2(randf_range(-24.0, 24.0), randf_range(-24.0, 24.0))
		if _arena.is_free(point, radius):
			return point
	return base


func _on_enemy_died(enemy: Enemy) -> void:
	alive -= 1
	if _config and enemy.data == _config.boss:
		_boss_active = false
		_boss_in = _config.boss_repeat
	enemy_killed.emit(enemy)
