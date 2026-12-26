class_name AttackStats
extends Resource
## What an attacker hits with. Weapons, contact damage and upgrades edit these.
## Duplicate before changing at runtime, or every user of the file changes.

enum Element { NONE, FIRE, ICE, LIGHTNING, POISON }

@export_range(0, 9999) var damage := 10
## Scales damage, for buffs and upgrades.
@export_range(0.0, 20.0) var damage_multiplier := 1.0
@export_range(0.0, 1.0) var crit_chance := 0.0
@export_range(1.0, 10.0) var crit_multiplier := 2.0
## Push speed given to the target, in pixels per second.
@export_range(0.0, 1000.0) var knockback := 0.0
## Carried to the target. No elemental effects exist yet.
@export var element := Element.NONE


## Rolls one hit. `direction` is the way the target gets pushed.
func roll(direction: Vector2) -> DamageInfo:
	var info := DamageInfo.new()
	info.is_critical = randf() < crit_chance
	info.amount = damage * damage_multiplier * (crit_multiplier if info.is_critical else 1.0)
	info.knockback = direction.normalized() * knockback
	info.element = element
	return info
