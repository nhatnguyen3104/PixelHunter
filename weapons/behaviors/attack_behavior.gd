class_name AttackBehavior
extends Resource
## What happens on one attack. Override perform().
## One instance is shared by every user, so keep no runtime state here.


## `direction` is a unit vector. Read current stats from `weapon`.
func perform(_weapon: Weapon, _direction: Vector2) -> void:
	push_error("This AttackBehavior does not implement perform().")
