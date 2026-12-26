class_name ChargerBehavior
extends EnemyBehavior
## Approaches, warns, dashes in a straight line, then rests.

enum { APPROACH, WINDUP, DASH, REST }

@export_range(20.0, 300.0) var trigger_distance := 100.0
@export_range(0.1, 3.0) var windup := 0.7
@export_range(50.0, 600.0) var dash_speed := 210.0
@export_range(0.1, 2.0) var dash_time := 0.6
@export_range(0.0, 3.0) var rest_time := 0.8


func tick(enemy: Enemy, _delta: float) -> Vector2:
	var to := enemy.to_target()
	match enemy.phase:
		WINDUP:
			if enemy.timer <= 0.0:
				enemy.phase = DASH
				enemy.timer = dash_time
			return Vector2.ZERO
		DASH:
			if enemy.timer <= 0.0:
				enemy.phase = REST
				enemy.timer = rest_time
				return Vector2.ZERO
			enemy.can_detour = false
			return enemy.aim_direction * dash_speed
		REST:
			if enemy.timer <= 0.0:
				enemy.phase = APPROACH
				enemy.cooldown = enemy.data.attack_cooldown
			return Vector2.ZERO
	if enemy.has_target() and enemy.cooldown <= 0.0 and to.length() < trigger_distance:
		enemy.phase = WINDUP
		enemy.timer = windup
		enemy.aim_direction = to.normalized()
		enemy.warn_line(enemy.position, enemy.aim_direction * dash_speed * dash_time, 12.0, windup)
		return Vector2.ZERO
	return to.normalized() * enemy.data.move_speed
