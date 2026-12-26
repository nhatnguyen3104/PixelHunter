class_name ProjectileBehavior
extends AttackBehavior
## Fires one or more projectiles.

@export var projectile_scene: PackedScene
## Projectiles per attack.
@export_range(1, 20) var count := 1
## Angle between neighbouring projectiles.
@export_range(0.0, 180.0) var spread_degrees := 10.0
## Extra enemies each projectile passes through.
@export_range(0, 20) var pierce := 0


func perform(weapon: Weapon, direction: Vector2) -> void:
	for i in count:
		var angle := deg_to_rad(spread_degrees) * (i - (count - 1) / 2.0)
		var projectile: Projectile = projectile_scene.instantiate()
		projectile.speed = weapon.data.projectile_speed
		projectile.lifetime = weapon.attack_range / weapon.data.projectile_speed
		projectile.pierce = pierce
		projectile.attack = weapon.attack
		weapon.add_child(projectile)
		projectile.launch(weapon.global_position, direction.rotated(angle))
