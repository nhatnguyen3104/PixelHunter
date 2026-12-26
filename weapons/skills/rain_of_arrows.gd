class_name RainOfArrowsSkill
extends ActiveSkill
## Arrows fall in waves on the target, or ahead of the wielder.

@export_range(10.0, 200.0) var radius := 48.0
@export_range(1, 20) var waves := 6
@export_range(0.05, 2.0) var wave_interval := 0.2
## Damage per wave, relative to one arrow.
@export_range(0.0, 10.0) var damage_scale := 0.8
@export_range(0.0, 300.0) var cast_distance := 100.0


func activate(weapon: Weapon, _direction: Vector2) -> void:
	var rain := ArrowRain.new()
	rain.skill = self
	rain.stats = weapon.attack.duplicate() as AttackStats
	rain.stats.damage_multiplier *= damage_scale
	rain.stats.knockback = 0.0
	rain.top_level = true
	rain.position = weapon.aim_point(cast_distance)
	weapon.add_child(rain)
