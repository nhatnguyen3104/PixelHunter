class_name Weapon
extends Node2D
## Runtime state of the equipped weapon: cooldowns and upgradeable stats.
## What it is comes from `data`; what an attack does comes from its behavior.
## Knows nothing about the player or input.

signal attacked(direction: Vector2)

## Set before adding to the tree.
@export var data: WeaponData

# Current values. Upgrades change these, never the data file.
var attack: AttackStats
var attack_speed := 1.0
var attack_range := 100.0:
	set(value):
		attack_range = value
		if _aim:
			_aim.attack_range = value
var upgrade_pool: UpgradePool
## Hooks for Multi Arrow, Piercing Arrow and Explosive Arrow upgrades.
var bonus_projectiles := 0
var bonus_pierce := 0
var explosion_radius := 0.0

## Set false to stop attacking, for example when the wielder dies.
var active := true

var _aim: AimController
var _cooldown := 0.0
var _skill_cooldown := 0.0

@onready var _pivot: Node2D = $Pivot
@onready var _sprite: Sprite2D = $Pivot/Sprite


func _ready() -> void:
	if not data:
		push_warning("Weapon has no WeaponData.")
		data = WeaponData.new()
	attack = AttackStats.new()
	attack.damage = data.base_damage
	attack.crit_chance = data.crit_chance
	attack.crit_multiplier = data.crit_multiplier
	attack.knockback = data.knockback
	attack.element = data.element
	attack_speed = data.attack_speed
	attack_range = data.attack_range
	upgrade_pool = data.upgrade_pool
	_sprite.texture = data.texture
	_sprite.position.x = data.texture_distance


func setup(aim: AimController) -> void:
	_aim = aim
	aim.attack_range = attack_range


## Sets current values from the data file plus this run's upgrades.
func apply_stats(stats: RunStats) -> void:
	attack.damage_multiplier = 1.0 + stats.total(Upgrade.Stat.DAMAGE)
	attack.crit_chance = minf(data.crit_chance + stats.total(Upgrade.Stat.CRIT_CHANCE), 1.0)
	attack.crit_multiplier = data.crit_multiplier + stats.total(Upgrade.Stat.CRIT_DAMAGE)
	attack.slow = minf(stats.total(Upgrade.Stat.FROST), 0.75)
	attack.slow_time = 2.0 if attack.slow > 0.0 else 0.0
	attack.burn = stats.total(Upgrade.Stat.FIRE)
	attack.poison = stats.total(Upgrade.Stat.POISON)
	attack.chain = stats.total(Upgrade.Stat.LIGHTNING)
	attack_speed = data.attack_speed * (1.0 + stats.total(Upgrade.Stat.ATTACK_SPEED))
	bonus_projectiles = roundi(stats.total(Upgrade.Stat.PROJECTILES))
	bonus_pierce = roundi(stats.total(Upgrade.Stat.PIERCE))
	explosion_radius = stats.total(Upgrade.Stat.BLAST_RADIUS)


## Uses the active skill if there is one and it has recharged.
func use_skill() -> void:
	if not active or not _aim or not data.active_skill or _skill_cooldown > 0.0:
		return
	_skill_cooldown = data.active_skill.cooldown
	data.active_skill.activate(self, _aim.direction)


## 0 right after use, 1 when ready.
func skill_ratio() -> float:
	if not data.active_skill or data.active_skill.cooldown <= 0.0:
		return 1.0
	return 1.0 - _skill_cooldown / data.active_skill.cooldown


## The wielder's feet, for ground-based effects.
func ground_position() -> Vector2:
	return global_position - AreaDamage.HIT_HEIGHT


## The auto-aim target's feet, or a point ahead.
func aim_point(distance: float) -> Vector2:
	if _aim and is_instance_valid(_aim.target):
		return _aim.target.global_position
	return ground_position() + (_aim.direction if _aim else Vector2.RIGHT) * distance


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_skill_cooldown = maxf(_skill_cooldown - delta, 0.0)
	if not _aim:
		return
	_pivot.rotation = _aim.direction.angle()
	# The small margin stops float error from adding a frame to each cooldown.
	if active and data.behavior and _cooldown < 0.001 and _aim.wants_attack():
		_cooldown = 1.0 / attack_speed
		data.behavior.perform(self, _aim.direction)
		attacked.emit(_aim.direction)
