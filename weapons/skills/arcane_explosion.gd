class_name ArcaneExplosionSkill
extends ActiveSkill
## Blast around the wielder that damages, pushes back and stuns.

@export_range(10.0, 300.0) var radius := 80.0
@export_range(0.0, 20.0) var damage_scale := 2.5
@export_range(0.0, 5.0) var stun_time := 1.2
@export_range(0.0, 1000.0) var knockback := 260.0


func activate(weapon: Weapon, _direction: Vector2) -> void:
	var stats := weapon.attack.duplicate() as AttackStats
	stats.damage_multiplier *= damage_scale
	stats.stun_time = stun_time
	stats.knockback = knockback
	var at := weapon.ground_position()
	Burst.spawn(weapon, at, radius, Color(0.7, 0.45, 1.0), 0.45)
	AreaDamage.apply(weapon, at, radius, stats, AreaDamage.MASK_ENEMY)
