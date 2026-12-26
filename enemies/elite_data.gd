class_name EliteData
extends Resource
## Turns any EnemyData into an elite.

@export var title := "Elite"
@export_range(1.0, 50.0) var health_scale := 6.0
@export_range(1.0, 10.0) var damage_scale := 1.5
@export_range(1.0, 20.0) var xp_scale := 6.0
@export_range(1, 20) var gem_count := 4
@export_range(0, 999) var heal_drop := 25
@export var tint := Color(1.0, 0.75, 0.35)
## Extra behavior run alongside the normal one. Its movement is ignored.
@export var ability: EnemyBehavior
