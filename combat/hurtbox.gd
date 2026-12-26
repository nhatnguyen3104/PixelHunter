class_name Hurtbox
extends Area2D
## The part of a character that can be hit. Applies damage to its Health.

## `dealt` is the damage after this target's reductions.
signal hit(info: DamageInfo, dealt: int)
signal dodged

@export var health: Health
## Above 1 takes more damage, below 1 takes less.
@export_range(0.0, 10.0) var damage_taken_multiplier := 1.0
## Subtracted from each hit, which still does at least 1.
@export_range(0, 999) var flat_reduction := 0
@export_range(0.0, 1.0) var dodge_chance := 0.0
## Seconds of immunity after a hit.
@export_range(0.0, 5.0) var invulnerability_time := 0.0

var _immune_for := 0.0


func _ready() -> void:
	set_physics_process(false)


## Returns false if the hit was ignored. A dodged hit counts as received, so
## the attack is used up.
func receive_hit(info: DamageInfo) -> bool:
	if _immune_for > 0.0 or not health or health.is_depleted():
		return false
	var dealt := roundi(info.amount * damage_taken_multiplier)
	if dealt <= 0:
		return false
	if invulnerability_time > 0.0:
		_immune_for = invulnerability_time
		set_physics_process(true)
	if randf() < dodge_chance:
		dodged.emit()
		return true
	dealt = maxi(dealt - flat_reduction, 1)
	health.take_damage(dealt)
	hit.emit(info, dealt)
	return true


# Runs only while immune.
func _physics_process(delta: float) -> void:
	_immune_for -= delta
	if _immune_for <= 0.0:
		set_physics_process(false)
