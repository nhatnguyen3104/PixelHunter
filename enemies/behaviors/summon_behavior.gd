class_name SummonBehavior
extends EnemyBehavior
## Calls helpers now and then. Works as a main behavior (keeps its distance) or
## as an elite ability.

@export var minion: EnemyData
@export_range(1, 10) var count := 2
@export_range(1.0, 60.0) var interval := 7.0
@export_range(20.0, 300.0) var preferred_distance := 100.0


func tick(enemy: Enemy, _delta: float) -> Vector2:
	if not enemy.has_target():
		return Vector2.ZERO
	if enemy.ability_cooldown <= 0.0:
		enemy.ability_cooldown = interval
		enemy.summon(minion, count)
	var to := enemy.to_target()
	if to.length() < preferred_distance:
		return -to.normalized() * enemy.data.move_speed
	return Vector2.ZERO
