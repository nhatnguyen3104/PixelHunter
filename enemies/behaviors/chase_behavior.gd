class_name ChaseBehavior
extends EnemyBehavior
## Walks at the target. With a slam radius (tanks) it also stops and strikes.
## Touch damage comes from the enemy's ContactDamage.

@export_range(0.0, 200.0) var slam_radius := 0.0
@export_range(0.1, 5.0) var windup := 0.8


func tick(enemy: Enemy, _delta: float) -> Vector2:
	var to := enemy.to_target()
	if enemy.phase == 1:
		if enemy.timer <= 0.0:
			enemy.strike(enemy.position, slam_radius)
			enemy.phase = 0
			enemy.cooldown = enemy.data.attack_cooldown
		return Vector2.ZERO
	if slam_radius > 0.0 and enemy.cooldown <= 0.0 and enemy.has_target() \
			and to.length() < slam_radius * 0.8:
		enemy.phase = 1
		enemy.timer = windup
		enemy.warn_circle(enemy.position, slam_radius, windup)
		return Vector2.ZERO
	return to.normalized() * enemy.data.move_speed if to.length() > 4.0 else Vector2.ZERO
