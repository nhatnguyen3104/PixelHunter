class_name RangedBehavior
extends EnemyBehavior
## Keeps its distance and shoots. The aim locks when the warning starts.

@export var projectile_scene: PackedScene
@export_range(20.0, 400.0) var preferred_distance := 110.0
@export_range(20.0, 600.0) var shoot_range := 170.0
@export_range(20.0, 600.0) var projectile_speed := 140.0
@export_range(0.1, 3.0) var windup := 0.5


func tick(enemy: Enemy, _delta: float) -> Vector2:
	var to := enemy.to_target()
	var distance := to.length()
	if enemy.phase == 1:
		if enemy.timer <= 0.0:
			enemy.shoot(projectile_scene, enemy.aim_direction, projectile_speed, shoot_range * 1.3)
			enemy.phase = 0
			enemy.cooldown = enemy.data.attack_cooldown
		return Vector2.ZERO
	if not enemy.has_target():
		return Vector2.ZERO
	if enemy.cooldown <= 0.0 and distance <= shoot_range:
		enemy.phase = 1
		enemy.timer = windup
		enemy.aim_direction = to.normalized()
		var from := enemy.position + AreaDamage.HIT_HEIGHT
		enemy.warn_line(from, enemy.aim_direction * shoot_range, 3.0, windup)
		return Vector2.ZERO
	if distance > preferred_distance + 20.0:
		return to.normalized() * enemy.data.move_speed
	if distance < preferred_distance - 30.0:
		return -to.normalized() * enemy.data.move_speed
	return Vector2.ZERO
