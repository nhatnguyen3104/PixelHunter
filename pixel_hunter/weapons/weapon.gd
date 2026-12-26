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


## Uses the active skill if there is one and it has recharged.
func use_skill() -> void:
	if not active or not _aim or not data.active_skill or _skill_cooldown > 0.0:
		return
	_skill_cooldown = data.active_skill.cooldown
	data.active_skill.activate(self, _aim.direction)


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
