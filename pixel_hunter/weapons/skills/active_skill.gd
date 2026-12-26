class_name ActiveSkill
extends Resource
## A weapon's triggered ability. Override activate(). No skills exist yet.
## One instance is shared, so the weapon tracks the cooldown.

@export var skill_name := ""
## Seconds.
@export_range(0.0, 600.0) var cooldown := 5.0


func activate(_weapon: Weapon, _direction: Vector2) -> void:
	push_error("This ActiveSkill does not implement activate().")
