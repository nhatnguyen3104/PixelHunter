class_name Player
extends CharacterBody2D
## The player character: movement and state. Reads no input; its owner sets
## move_direction (and optionally aim_direction) and calls attack().

signal state_changed(state: State)
## Emitted after the death animation has finished.
signal died

enum State { IDLE, MOVE, ATTACK, HURT, DEAD }

## Limits that keep stacked defensive upgrades from making the player immortal.
const MAX_REDUCTION := 0.6
const MAX_DODGE := 0.5

@export_group("Movement")
## Top speed in pixels per second.
@export_range(0.0, 500.0) var move_speed := 90.0
## How fast top speed is reached, in pixels per second squared.
@export_range(0.0, 5000.0) var acceleration := 900.0
## How fast the player stops.
@export_range(0.0, 5000.0) var friction := 1200.0
## Snap analog input (stick, touch joystick) to eight directions.
@export var eight_way := true

## Desired direction, length 0..1.
var move_direction := Vector2.ZERO
## Where combat is aiming. Overrides movement for facing while non-zero.
var aim_direction := Vector2.ZERO
## Unit vector the character looks along. Keeps its value when standing still.
var facing := Vector2.RIGHT
var state := State.IDLE
## The equipped weapon, or null.
var weapon: Weapon
## Upgrades taken this run.
var run_stats := RunStats.new()

# Walking speed and max health before upgrades.
var _base_move_speed := 0.0
var _base_max_health := 0
var _healing := 0.0
# Velocity from walking alone, without knockback.
var _walk_velocity := Vector2.ZERO

@onready var health: Health = $Health
@onready var aim: AimController = $AimController
@onready var pickups: PickupCollector = $PickupCollector
@onready var _weapon_socket: Node2D = $WeaponSocket
@onready var _knockback: Knockback = $Knockback
@onready var _visual: PlayerVisual = $Visual
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_base_move_speed = move_speed
	_base_max_health = health.max_health
	health.damaged.connect(_on_damaged)
	_hurtbox.hit.connect(_on_hit)
	_hurtbox.dodged.connect(_on_dodged)
	health.depleted.connect(_on_depleted)
	_visual.animation_finished.connect(_on_animation_finished)
	_visual.show_state(state)


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return

	_regenerate(delta)
	aim_direction = aim.direction if aim.is_engaged() else Vector2.ZERO
	var direction := _movement_direction()
	var rate := friction if direction.is_zero_approx() else acceleration
	_walk_velocity = _walk_velocity.move_toward(direction * move_speed, rate * delta)
	velocity = _walk_velocity + _knockback.step(delta)
	move_and_slide()
	_stop_at_walls()
	_update_facing(direction)

	# Attack and hurt last until their animation ends.
	if state == State.IDLE or state == State.MOVE:
		_set_state(_locomotion_state())


## Takes ownership of the weapon and replaces any current one.
func equip(new_weapon: Weapon) -> void:
	if weapon:
		weapon.queue_free()
	weapon = new_weapon
	_weapon_socket.add_child(weapon)
	weapon.setup(aim)
	weapon.apply_stats(run_stats)
	weapon.attacked.connect(attack.unbind(1))


## Recalculates everything upgrades can change.
func refresh_stats() -> void:
	move_speed = _base_move_speed * (1.0 + run_stats.total(Upgrade.Stat.MOVE_SPEED))
	var max_health := _base_max_health + roundi(run_stats.total(Upgrade.Stat.MAX_HP))
	health.raise_max(max_health - health.max_health)
	_hurtbox.flat_reduction = roundi(run_stats.total(Upgrade.Stat.DEFENSE))
	_hurtbox.damage_taken_multiplier = 1.0 - minf(run_stats.total(Upgrade.Stat.DAMAGE_REDUCTION), MAX_REDUCTION)
	_hurtbox.dodge_chance = minf(run_stats.total(Upgrade.Stat.DODGE), MAX_DODGE)
	if weapon:
		weapon.apply_stats(run_stats)


## Plays the attack animation. The weapon does the actual attack.
func attack() -> void:
	if state == State.IDLE or state == State.MOVE:
		_set_state(State.ATTACK)


func _regenerate(delta: float) -> void:
	if health.current >= health.max_health:
		_healing = 0.0
		return
	_healing += run_stats.total(Upgrade.Stat.REGEN) * delta
	if _healing >= 1.0:
		var whole := int(_healing)
		_healing -= whole
		health.heal(whole)


## Input limited to length 1, so diagonals are no faster than straight lines.
func _movement_direction() -> Vector2:
	var direction := move_direction.limit_length()
	if eight_way and not direction.is_zero_approx():
		var angle := snappedf(direction.angle(), PI / 4.0)
		direction = Vector2.from_angle(angle) * direction.length()
	return direction


func _update_facing(direction: Vector2) -> void:
	var look := direction if aim_direction.is_zero_approx() else aim_direction
	if look.is_zero_approx():
		return
	facing = look.normalized()
	_visual.face(facing.x)


# Drops the walking speed that is pushing into something solid.
func _stop_at_walls() -> void:
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		if _walk_velocity.dot(normal) < 0.0:
			_walk_velocity = _walk_velocity.slide(normal)


func _on_hit(info: DamageInfo, _dealt: int) -> void:
	if not health.is_depleted():
		_knockback.push(info.knockback)


func _on_dodged() -> void:
	Burst.spawn(get_parent(), position + AreaDamage.HIT_HEIGHT, 12.0, Color(0.4, 0.95, 1.0))


func _locomotion_state() -> State:
	return State.IDLE if move_direction.is_zero_approx() else State.MOVE


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	_visual.show_state(state)
	state_changed.emit(state)


func _on_damaged(_amount: int) -> void:
	if not health.is_depleted():
		_set_state(State.HURT)


func _on_depleted() -> void:
	velocity = Vector2.ZERO
	_walk_velocity = Vector2.ZERO
	aim.process_mode = Node.PROCESS_MODE_DISABLED
	if weapon:
		weapon.active = false
	_hurtbox.set_deferred(&"monitorable", false)
	pickups.set_deferred(&"monitorable", false)
	_set_state(State.DEAD)


func _on_animation_finished() -> void:
	match state:
		State.ATTACK, State.HURT:
			_set_state(_locomotion_state())
		State.DEAD:
			died.emit()
