class_name WeaponData
extends Resource
## Everything that defines one weapon. Read only at runtime: Weapon copies the
## values that upgrades may change.

@export var weapon_name := ""
## Shown in the player's hand.
@export var texture: Texture2D
## Distance from the player's chest, along the aim.
@export var texture_distance := 8.0

@export_group("Damage")
@export_range(0, 9999) var base_damage := 10
@export_range(0.0, 1.0) var crit_chance := 0.0
@export_range(1.0, 10.0) var crit_multiplier := 2.0
@export_range(0.0, 1000.0) var knockback := 0.0
@export var element := AttackStats.Element.NONE

@export_group("Attack")
## Attacks per second.
@export_range(0.1, 20.0) var attack_speed := 1.0
## In pixels. Also the auto-aim range.
@export_range(1.0, 1000.0) var attack_range := 100.0
## Used by projectile behaviors only. Very fast shots can skip small targets.
@export_range(0.0, 600.0) var projectile_speed := 0.0
## What one attack does.
@export var behavior: AttackBehavior

@export_group("Extras")
## Optional. Triggered by the "skill" input.
@export var active_skill: ActiveSkill
## Upgrades offered only while this weapon is equipped.
@export var upgrade_pool: UpgradePool
