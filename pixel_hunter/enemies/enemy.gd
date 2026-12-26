class_name Enemy
extends CharacterBody2D
## Chases its target. Without a target it only reacts to being hit.

signal died

const XP_GEM := preload("res://gameplay/pickups/xp_gem.tscn")

## XP dropped on death.
@export_range(0, 999) var xp_value := 3
@export_range(0.0, 500.0) var move_speed := 38.0

## Who to chase. Set by whoever spawns the enemy.
var target: Player

# Set while walking around a block.
var _detour := Vector2.ZERO
var _detour_time := 0.0
var _blocked_normal := Vector2.ZERO

@onready var health: Health = $Health
@onready var _knockback: Knockback = $Knockback
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	set_physics_process(target != null)
	_hurtbox.hit.connect(_on_hit)
	health.depleted.connect(_on_depleted)


func _physics_process(delta: float) -> void:
	var to_target := Vector2.ZERO
	if is_instance_valid(target) and not target.health.is_depleted():
		to_target = target.global_position - global_position
	var heading := to_target.normalized() if to_target.length() > 4.0 else Vector2.ZERO
	if _detour_time > 0.0:
		_detour_time -= delta
		heading = _detour

	velocity = heading * move_speed + _knockback.step(delta)
	move_and_slide()
	if not is_zero_approx(heading.x):
		_sprite.flip_h = heading.x < 0.0

	if _detour_time <= 0.0 and not heading.is_zero_approx() \
			and get_real_velocity().length() < move_speed * 0.35:
		_start_detour(to_target)
	if not target and _knockback.velocity.is_zero_approx():
		set_physics_process(false)


# Stuck flat against a block: walk along its face for a moment.
func _start_detour(to_target: Vector2) -> void:
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		if collision.get_collider() is StaticBody2D:
			var normal := collision.get_normal()
			# Keep going the same way round the same face, or it would turn back.
			if not normal.is_equal_approx(_blocked_normal):
				_blocked_normal = normal
				var along := normal.orthogonal()
				var side := signf(along.dot(to_target))
				_detour = along * (side if side != 0.0 else 1.0)
			_detour_time = 0.6
			return


func _on_hit(info: DamageInfo, _dealt: int) -> void:
	_knockback.push(info.knockback)
	set_physics_process(true)


func _on_depleted() -> void:
	_drop_xp()
	died.emit()
	queue_free()


func _drop_xp() -> void:
	if xp_value <= 0:
		return
	var gem: XpGem = XP_GEM.instantiate()
	gem.value = xp_value
	gem.position = position
	# Deferred: death happens during a physics callback.
	get_parent().add_child.call_deferred(gem)
