class_name EnemySpawner
extends Node
## Spawns enemies off screen, faster and tougher as the run goes on.
## Enemies are added to the arena.

signal enemy_killed

@export var enemy_scene: PackedScene
## Seconds between spawns at the start and at full difficulty.
@export_range(0.1, 30.0) var start_interval := 2.2
@export_range(0.1, 30.0) var end_interval := 0.7
## Seconds to reach full difficulty.
@export_range(1.0, 3600.0) var ramp_seconds := 150.0
@export_range(1, 200) var max_alive := 30
## Enemy health grows by its base value every this many seconds.
@export_range(1.0, 3600.0) var health_doubling_seconds := 150.0
@export_range(0.0, 1000.0) var min_distance := 200.0

var elapsed := 0.0
var alive := 0

var _arena: Arena
var _player: Player
var _cooldown := 1.0


func _ready() -> void:
	set_physics_process(false)


func setup(arena: Arena, player: Player) -> void:
	_arena = arena
	_player = player
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if _player.health.is_depleted():
		return
	elapsed += delta
	_cooldown -= delta
	if _cooldown <= 0.0 and alive < max_alive:
		_cooldown = lerpf(start_interval, end_interval, minf(elapsed / ramp_seconds, 1.0))
		_spawn()


func _spawn() -> void:
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.position = _spawn_point()
	enemy.target = _player
	var health := enemy.get_node(^"Health") as Health
	health.max_health = roundi(health.max_health * (1.0 + elapsed / health_doubling_seconds))
	enemy.died.connect(_on_enemy_died)
	alive += 1
	_arena.add_child(enemy)


# Prefers a free spot that is off screen and away from the player.
func _spawn_point() -> Vector2:
	var viewport := get_viewport()
	var on_screen := (viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()).grow(16.0)
	var best := Vector2.ZERO
	var best_distance := -1.0
	for attempt in 24:
		var point := _arena.random_point()
		if not _arena.is_free(point, 10.0):
			continue
		var distance := point.distance_to(_player.position)
		if distance >= min_distance and not on_screen.has_point(point):
			return point
		if distance > best_distance:
			best = point
			best_distance = distance
	return best


func _on_enemy_died() -> void:
	alive -= 1
	enemy_killed.emit()
