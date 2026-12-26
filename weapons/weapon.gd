class_name Weapon
extends Node2D
## Base class for all weapons. Handles stats, cooldown and when to attack.
## Subclasses override _perform_attack(). Aim comes from an AimController,
## so weapons know nothing about the player or input.

signal attacked(direction: Vector2)

## Damage, critical chance, knockback and element.
@export var attack: AttackStats
## Upgrades offered only while this weapon is equipped.
@export var upgrade_pool: UpgradePool
## Attacks per second.
@export_range(0.1, 20.0) var attack_speed := 1.0
## In pixels. Also sets the auto-aim range.
@export_range(1.0, 1000.0) var attack_range := 100.0:
	set(value):
		attack_range = value
		if _aim:
			_aim.attack_range = value

## Set false to stop attacking, for example when the wielder dies.
var active := true

var _aim: AimController
var _cooldown := 0.0


func _ready() -> void:
	# A private copy, so upgrades to one weapon do not edit the data file.
	attack = attack.duplicate() if attack else AttackStats.new()


func setup(aim: AimController) -> void:
	_aim = aim
	aim.attack_range = attack_range


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if not _aim:
		return
	_point_at(_aim.direction)
	# The small margin stops float error from adding a frame to each cooldown.
	if active and _cooldown < 0.001 and _aim.wants_attack():
		_cooldown = 1.0 / attack_speed
		_perform_attack(_aim.direction)
		attacked.emit(_aim.direction)


## Override: do one attack along `direction` (a unit vector).
func _perform_attack(_direction: Vector2) -> void:
	pass


## Override to turn the weapon's visuals toward the aim.
func _point_at(_direction: Vector2) -> void:
	pass
