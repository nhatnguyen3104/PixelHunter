class_name Enemy
extends CharacterBody2D
## Shared body for every enemy. `data` gives its stats, its behavior decides
## what it does, and `elite` optionally strengthens it.

signal died
signal summon_requested(minion: EnemyData, at: Vector2)

const XP_GEM := preload("res://gameplay/pickups/xp_gem.tscn")
const HEART := preload("res://gameplay/pickups/health_pickup.tscn")

const STATUS_TIME := 3.0
const STATUS_TICK := 0.5
const MAX_POISON_STACKS := 5
const CHAIN_RANGE := 80.0
const CHAIN_TARGETS := 2

## Set these before adding to the tree.
@export var data: EnemyData
@export var elite: EliteData
var health_scale := 1.0
var damage_scale := 1.0
var speed_scale := 1.0
var target: Player

# Behavior state. Behaviors are shared, so it lives here.
var phase := 0
var timer := 0.0
var cooldown := 1.0
var ability_cooldown := 3.0
var aim_direction := Vector2.RIGHT
var marks: Array[Vector2] = []
var enraged := false
var can_detour := true

var _attack_stats: AttackStats
var _tint := Color.WHITE
var _slow := 0.0
var _slow_time := 0.0
var _stun_time := 0.0
var _burn_dps := 0.0
var _burn_time := 0.0
var _poison_dps := 0.0
var _poison_stacks := 0
var _poison_time := 0.0
var _status_tick := STATUS_TICK
# Set while walking around a block.
var _detour := Vector2.ZERO
var _detour_time := 0.0
var _blocked_normal := Vector2.ZERO

@onready var health: Health = $Health
@onready var _knockback: Knockback = $Knockback
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sprite: Sprite2D = $Sprite
@onready var _contact: ContactDamage = $ContactDamage


func _ready() -> void:
	if not data:
		push_error("Enemy has no EnemyData.")
		queue_free()
		return
	_apply_data()
	set_physics_process(target != null)
	_hurtbox.hit.connect(_on_hit)
	health.depleted.connect(_on_depleted)


func has_target() -> bool:
	return is_instance_valid(target) and not target.health.is_depleted()


## Zero when there is nothing to chase.
func to_target() -> Vector2:
	return target.position - position if has_target() else Vector2.ZERO


## Area hit against the player, centred on the ground.
func strike(at: Vector2, radius: float) -> void:
	Burst.spawn(get_parent(), at, radius, Color(1.0, 0.45, 0.25))
	AreaDamage.apply(self, at, radius, _attack_stats, AreaDamage.MASK_PLAYER)


func shoot(scene: PackedScene, direction: Vector2, speed: float, reach: float) -> void:
	var bolt: Projectile = scene.instantiate()
	bolt.speed = speed
	bolt.lifetime = reach / speed
	bolt.attack = _attack_stats
	# Beside the enemy, so the shot survives its death.
	get_parent().add_child(bolt)
	bolt.launch(global_position + AreaDamage.HIT_HEIGHT, direction)


func summon(minion: EnemyData, count: int) -> void:
	if not minion:
		return
	Burst.spawn(get_parent(), position, 24.0, Color(0.6, 0.4, 1.0), 0.4)
	for i in count:
		summon_requested.emit(minion, position + Vector2.from_angle(TAU * i / count) * 24.0)


func warn_circle(at: Vector2, radius: float, time: float) -> void:
	var warning := Telegraph.new()
	warning.radius = radius
	_add_warning(warning, at, time)


func warn_line(from: Vector2, line: Vector2, width: float, time: float) -> void:
	var warning := Telegraph.new()
	warning.line = line
	warning.width = width
	_add_warning(warning, from, time)


func enrage() -> void:
	enraged = true
	_tint = Color(1.0, 0.6, 0.55)
	_sprite.modulate = _tint
	Burst.spawn(get_parent(), position, 60.0, Color(1.0, 0.3, 0.2), 0.6)


func _add_warning(warning: Telegraph, at: Vector2, time: float) -> void:
	warning.duration = time
	warning.top_level = true
	warning.position = at
	add_child(warning)


func _apply_data() -> void:
	var total_damage := damage_scale * (elite.damage_scale if elite else 1.0)
	health.max_health = roundi(data.max_health * health_scale * (elite.health_scale if elite else 1.0))
	health.reset()
	_knockback.resistance = data.knockback_resistance
	_sprite.texture = data.texture
	var height := data.texture.get_height() if data.texture else 16
	_sprite.position = Vector2(0, -floorf(height / 2.0))
	_tint = elite.tint if elite else Color.WHITE
	_sprite.modulate = _tint
	# New shapes per enemy: the ones in the scene are shared by every instance.
	_set_shape($CollisionShape2D, data.body_radius, -data.body_radius)
	_set_shape($Hurtbox/CollisionShape2D, data.body_radius + 1.0, -data.body_radius - 2.0)
	_set_shape($ContactDamage/CollisionShape2D, data.body_radius + 1.0, -data.body_radius - 2.0)

	_attack_stats = AttackStats.new()
	_attack_stats.damage = roundi(data.attack_damage * total_damage)
	_attack_stats.knockback = 160.0
	var touch := _attack_stats.duplicate() as AttackStats
	touch.damage = roundi(data.contact_damage * total_damage)
	_contact.attack = touch
	_contact.interval = data.attack_cooldown
	($HealthBar as EnemyHealthBar).configure(height, data.body_radius * 2.0 + 2.0)


func _set_shape(node: CollisionShape2D, radius: float, y: float) -> void:
	var shape := CircleShape2D.new()
	shape.radius = radius
	node.shape = shape
	node.position = Vector2(0, y)


func _physics_process(delta: float) -> void:
	cooldown -= delta
	ability_cooldown -= delta
	timer -= delta
	_stun_time -= delta
	_tick_statuses(delta)
	if health.is_depleted():
		return
	if _slow_time > 0.0:
		_slow_time -= delta
		if _slow_time <= 0.0:
			_slow = 0.0
			_sprite.modulate = _tint

	can_detour = true
	var desired := Vector2.ZERO
	if _stun_time <= 0.0 and data.behavior:
		desired = data.behavior.tick(self, delta)
		if elite and elite.ability:
			elite.ability.tick(self, delta)
	desired *= 1.0 - _slow
	if can_detour:
		desired *= speed_scale
	if can_detour and _detour_time > 0.0 and not desired.is_zero_approx():
		_detour_time -= delta
		desired = _detour * desired.length()

	velocity = desired + _knockback.step(delta)
	move_and_slide()
	if not is_zero_approx(desired.x):
		_sprite.flip_h = desired.x < 0.0

	if can_detour and _detour_time <= 0.0 and not desired.is_zero_approx() \
			and get_real_velocity().length() < desired.length() * 0.35:
		_start_detour(to_target())
	if not target and _knockback.velocity.is_zero_approx():
		set_physics_process(false)


# Stuck flat against a block: walk along its face for a moment.
func _start_detour(toward: Vector2) -> void:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		if collision.get_collider() is StaticBody2D:
			var normal := collision.get_normal()
			# Keep going the same way round the same face, or it would turn back.
			if not normal.is_equal_approx(_blocked_normal):
				_blocked_normal = normal
				var along := normal.orthogonal()
				var side := signf(along.dot(toward))
				_detour = along * (side if side != 0.0 else 1.0)
			_detour_time = 0.6
			return


func _on_hit(info: DamageInfo, _dealt: int) -> void:
	_knockback.push(info.knockback)
	if info.slow_time > 0.0:
		_slow = info.slow
		_slow_time = info.slow_time
		_sprite.modulate = _tint * Color(0.6, 0.75, 1.0)
	if info.stun_time > 0.0 and not data.stun_immune:
		_stun_time = info.stun_time
		_interrupt()
	if info.burn_dps > 0.0:
		# The strongest burn wins; a new hit restarts it.
		_burn_dps = maxf(_burn_dps if _burn_time > 0.0 else 0.0, info.burn_dps)
		_burn_time = STATUS_TIME
	if info.poison_dps > 0.0:
		# Poison stacks instead.
		_poison_stacks = mini(_poison_stacks + 1, MAX_POISON_STACKS) if _poison_time > 0.0 else 1
		_poison_dps = info.poison_dps
		_poison_time = STATUS_TIME
	if info.chain_damage > 0.0:
		_chain_lightning.call_deferred(info.chain_damage)
	set_physics_process(true)


func _tick_statuses(delta: float) -> void:
	if _burn_time <= 0.0 and _poison_time <= 0.0:
		return
	_burn_time -= delta
	_poison_time -= delta
	_status_tick -= delta
	if _status_tick > 0.0:
		return
	_status_tick = STATUS_TICK
	if _burn_time > -STATUS_TICK:
		_damage_over_time(_burn_dps, Color(1.0, 0.55, 0.2))
	if _poison_time > -STATUS_TICK:
		_damage_over_time(_poison_dps * _poison_stacks, Color(0.5, 1.0, 0.3))


func _damage_over_time(dps: float, color: Color) -> void:
	if dps <= 0.0 or health.is_depleted():
		return
	var amount := maxi(roundi(dps * STATUS_TICK), 1)
	DamageNumber.spawn(get_parent(), position + Vector2(0, -22), amount, color, false)
	health.take_damage(amount)


# Jumps to the closest other enemies. The jump carries no effects, so it cannot
# chain again.
func _chain_lightning(damage: float) -> void:
	if not is_inside_tree():
		return
	var near: Array[Enemy] = []
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var other := node as Enemy
		if other and other != self and not other.health.is_depleted() \
				and position.distance_to(other.position) <= CHAIN_RANGE:
			near.append(other)
	near.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return position.distance_squared_to(a.position) < position.distance_squared_to(b.position))
	for other in near.slice(0, CHAIN_TARGETS):
		var info := DamageInfo.new()
		info.amount = damage
		info.element = AttackStats.Element.LIGHTNING
		Burst.spawn(get_parent(), other.position + AreaDamage.HIT_HEIGHT, 9.0, Color(1.0, 0.95, 0.4), 0.2)
		(other.get_node(^"Hurtbox") as Hurtbox).receive_hit(info)


# A stun cancels the attack being prepared, and its warnings.
func _interrupt() -> void:
	for child in get_children():
		if child is Telegraph:
			child.queue_free()
	phase = 0
	cooldown = maxf(cooldown, 0.5)


func _on_depleted() -> void:
	_drop_rewards()
	var fade := DeathFade.new()
	fade.texture = data.texture
	fade.position = position + _sprite.position
	fade.modulate = _tint
	fade.flip_h = _sprite.flip_h
	get_parent().add_child.call_deferred(fade)
	Burst.spawn(get_parent(), position, data.body_radius * 2.5, Color.WHITE)
	died.emit()
	queue_free()


func _drop_rewards() -> void:
	var total := roundi(data.xp_value * (elite.xp_scale if elite else 1.0))
	var gems := elite.gem_count if elite else data.gem_count
	for i in gems:
		@warning_ignore("integer_division")
		var value := total / gems + (1 if i < total % gems else 0)
		if value > 0:
			var gem: XpGem = XP_GEM.instantiate()
			gem.value = value
			_drop(gem, i, gems)
	var heal := elite.heal_drop if elite else data.heal_drop
	if heal > 0:
		var heart: HealthPickup = HEART.instantiate()
		heart.value = heal
		_drop(heart, 0, 1)


func _drop(pickup: Node2D, index: int, total: int) -> void:
	var spread := Vector2.ZERO if total == 1 else Vector2.from_angle(TAU * index / total) * 10.0
	pickup.position = position + spread
	# Deferred: death happens during a physics callback.
	get_parent().add_child.call_deferred(pickup)
