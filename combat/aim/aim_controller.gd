class_name AimController
extends Node2D
## Decides where to aim. Weapons read `direction` and `target`.
## Knows nothing about UI or input devices; its owner feeds set_manual_input().
##
## A valid target is a physics body on the "enemy" layer, visible, within
## attack_range, whose child "Health" (if it has one) is not depleted, with no
## wall in the way.

signal mode_changed(mode: Mode)
signal target_changed(target: Node2D)

enum Mode { AUTO, MANUAL }

@export var settings: AimSettings
## In pixels. The equipped weapon should set this.
@export_range(1.0, 1000.0) var attack_range := 110.0:
	set(value):
		attack_range = value
		if _shape:
			_shape.radius = value
## Another enemy must be this much closer to take over, to stop flickering.
@export_range(0.0, 64.0) var switch_margin := 4.0

var mode := Mode.AUTO
## Unit vector. Keeps the last valid value when there is nothing to aim at.
var direction := Vector2.RIGHT
## Current auto-aim target, or null. Always null in manual mode.
var target: Node2D

var _manual_active := false

@onready var _sight: RayCast2D = $Sight
var _shape: CircleShape2D
# Bodies overlapping the range, kept by signals so nothing is allocated per frame.
var _candidates: Array[Node2D] = []

@onready var _range: Area2D = $Range


func _ready() -> void:
	if not settings:
		settings = AimSettings.new()
	_shape = CircleShape2D.new()
	_shape.radius = attack_range
	$Range/CollisionShape2D.shape = _shape
	_range.body_entered.connect(_candidates.append)
	_range.body_exited.connect(_candidates.erase)


## Call every physics frame. `active` is true while the player holds an aim
## control; `vector` may be zero, which keeps the last direction.
func set_manual_input(active: bool, vector: Vector2) -> void:
	_manual_active = active
	if active and settings.preference != AimSettings.Preference.AUTO_ONLY \
			and not vector.is_zero_approx():
		direction = vector.normalized()


## True when there is a deliberate aim: manual control, or a live target.
func is_engaged() -> bool:
	return mode == Mode.MANUAL or target != null


## True when a weapon should attack: a live target, or the player aiming.
func wants_attack() -> bool:
	return target != null or (mode == Mode.MANUAL and _manual_active)


func _physics_process(_delta: float) -> void:
	_set_mode(_wanted_mode())
	if mode == Mode.MANUAL:
		# Manual-only with nothing held stays in MANUAL, keeping its direction.
		_set_target(null)
		return

	_set_target(_find_target())
	if target:
		var offset := target.global_position - global_position
		if not offset.is_zero_approx():
			direction = offset.normalized()


func _wanted_mode() -> Mode:
	match settings.preference:
		AimSettings.Preference.AUTO_ONLY:
			return Mode.AUTO
		AimSettings.Preference.MANUAL_ONLY:
			return Mode.MANUAL
	return Mode.MANUAL if _manual_active else Mode.AUTO


func _find_target() -> Node2D:
	var range_squared := attack_range * attack_range
	var best: Node2D = null
	var best_distance := INF
	for body in _candidates:
		if not _is_valid(body):
			continue
		var distance := global_position.distance_to(body.global_position)
		if body == target:
			distance -= switch_margin
		if distance < best_distance \
				and global_position.distance_squared_to(body.global_position) <= range_squared \
				and _can_see(body):
			best = body
			best_distance = distance
	return best


# Checked at the height arrows fly. A RayCast2D node allocates nothing.
func _can_see(body: Node2D) -> bool:
	_sight.target_position = body.global_position - global_position
	_sight.force_raycast_update()
	return not _sight.is_colliding()


func _is_valid(body: Node2D) -> bool:
	if not is_instance_valid(body) or body.is_queued_for_deletion() or not body.is_visible_in_tree():
		return false
	var health := body.get_node_or_null(^"Health") as Health
	return health == null or not health.is_depleted()


func _set_mode(new_mode: Mode) -> void:
	if new_mode != mode:
		mode = new_mode
		mode_changed.emit(mode)


func _set_target(new_target: Node2D) -> void:
	# A freed target compares equal to null, so check for that case too.
	if new_target == target and (new_target != null or typeof(target) == TYPE_NIL):
		return
	target = new_target
	target_changed.emit(target)
