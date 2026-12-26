class_name EnemyData
extends Resource
## Everything that defines one enemy. Read only at runtime.

@export var display_name := ""
@export var texture: Texture2D
@export_range(2.0, 32.0) var body_radius := 6.0
@export var behavior: EnemyBehavior

@export_group("Stats")
@export_range(1, 9999) var max_health := 30
@export_range(0.0, 500.0) var move_speed := 38.0
@export_range(0.0, 1.0) var knockback_resistance := 0.0
@export var stun_immune := false

@export_group("Damage")
@export_range(0, 9999) var contact_damage := 10
## Damage of the behavior's own attack (shot, slam).
@export_range(0, 9999) var attack_damage := 10
## Seconds between attacks, also between contact hits.
@export_range(0.1, 30.0) var attack_cooldown := 1.0

@export_group("Rewards")
@export_range(0, 999) var xp_value := 3
@export_range(1, 20) var gem_count := 1
## Health restored by a dropped heart. 0 drops none.
@export_range(0, 999) var heal_drop := 0

@export_group("Spawning")
## Seconds into the run before this enemy appears.
@export_range(0.0, 3600.0) var unlock_time := 0.0
@export_range(0.0, 100.0) var spawn_weight := 1.0
