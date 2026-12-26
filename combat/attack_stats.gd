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
## Carried to the target.
@export var element := Element.NONE

@export_group("Crowd control")
## Fraction of speed removed: 0.4 means 40% slower.
@export_range(0.0, 0.9) var slow := 0.0
@export_range(0.0, 10.0) var slow_time := 0.0
@export_range(0.0, 10.0) var stun_time := 0.0

@export_group("Elemental")
## Damage per second, as a fraction of the hit that caused it.
@export_range(0.0, 5.0) var burn := 0.0
@export_range(0.0, 5.0) var poison := 0.0
## Damage that jumps to nearby enemies, as a fraction of the hit.
@export_range(0.0, 5.0) var chain := 0.0


## Rolls one hit. `direction` is the way the target gets pushed.
func roll(direction: Vector2) -> DamageInfo:
	var info := DamageInfo.new()
	info.is_critical = randf() < crit_chance
	info.amount = damage * damage_multiplier * (crit_multiplier if info.is_critical else 1.0)
	info.knockback = direction.normalized() * knockback
	info.element = element
	info.slow = slow
	info.slow_time = slow_time
	info.stun_time = stun_time
	info.burn_dps = info.amount * burn
	info.poison_dps = info.amount * poison
	info.chain_damage = info.amount * chain
	return info
