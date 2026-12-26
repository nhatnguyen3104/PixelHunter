class_name ProjectileBehavior
extends AttackBehavior
## Fires one or more projectiles, which may explode. Shared: upgrades change the
## bonus values on Weapon, never this resource.

@export var projectile_scene: PackedScene
## Projectiles per attack.
@export_range(1, 20) var count := 1
## Angle between neighbouring projectiles.
@export_range(0.0, 180.0) var spread_degrees := 10.0
## Extra enemies each projectile passes through.
@export_range(0, 20) var pierce := 0

@export_group("Explosion")
## 0 means no explosion.
@export_range(0.0, 200.0) var explosion_radius := 0.0
## Damage to others in the blast, relative to a direct hit.
@export_range(0.0, 5.0) var explosion_damage := 0.7
@export var effect_color := Color(1.0, 0.6, 0.2)

@export_group("Crowd control")
@export_range(0.0, 0.9) var slow := 0.0
@export_range(0.0, 10.0) var slow_time := 0.0


func perform(weapon: Weapon, direction: Vector2) -> void:
	var total := count + weapon.bonus_projectiles
	var radius := explosion_radius + weapon.explosion_radius
	for i in total:
		var angle := deg_to_rad(spread_degrees) * (i - (total - 1) / 2.0)
		var stats := weapon.attack.duplicate() as AttackStats
		stats.slow = maxf(stats.slow, slow)
		stats.slow_time = maxf(stats.slow_time, slow_time)
		var projectile: Projectile = projectile_scene.instantiate()
		projectile.speed = weapon.data.projectile_speed
		projectile.lifetime = weapon.attack_range / weapon.data.projectile_speed
		projectile.pierce = pierce + weapon.bonus_pierce
		projectile.attack = stats
		if radius > 0.0:
			projectile.ended.connect(_explode.bind(weapon, stats, radius))
		weapon.add_child(projectile)
		projectile.launch(weapon.global_position, direction.rotated(angle))


func _explode(at: Vector2, direct: Hurtbox, weapon: Weapon, stats: AttackStats, radius: float) -> void:
	var blast := stats.duplicate() as AttackStats
	blast.damage_multiplier *= explosion_damage
	# Projectiles fly at chest height; the blast is measured on the ground.
	var ground := at - AreaDamage.HIT_HEIGHT
	Burst.spawn(weapon, at, radius, effect_color)
	# Deferred: this runs inside a physics callback.
	_blast_area.call_deferred(weapon, ground, radius, blast, direct)


func _blast_area(weapon: Weapon, ground: Vector2, radius: float, stats: AttackStats, direct: Hurtbox) -> void:
	AreaDamage.apply(weapon, ground, radius, stats, AreaDamage.MASK_ENEMY, direct)
