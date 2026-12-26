class_name Projectile
extends Area2D
## Flies straight, hits Hurtboxes, stops at walls, expires after `lifetime`.
## The collision mask decides whom it can hit.

## For upgrades and effects that react to a hit.
signal hit(hurtbox: Hurtbox, info: DamageInfo)
## Emitted once when the projectile is used up. `direct` is null unless a
## target stopped it.
signal ended(at: Vector2, direct: Hurtbox)

@export_range(1.0, 1000.0) var speed := 200.0
## Seconds.
@export_range(0.05, 20.0) var lifetime := 2.0
## Extra targets it passes through.
@export_range(0, 20) var pierce := 0
@export var attack: AttackStats

var direction := Vector2.RIGHT

var _age := 0.0
var _hits: Array[Hurtbox] = []
var _done := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


## Call after adding to the tree and setting speed, lifetime, pierce and attack.
func launch(from: Vector2, toward: Vector2) -> void:
	global_position = from
	direction = toward.normalized()
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	if _age >= lifetime:
		_finish()
		return
	var step := minf(delta, lifetime - _age)
	position += direction * speed * step
	_age += step


# Only walls and other solid world bodies are in the mask.
func _on_body_entered(_body: Node2D) -> void:
	_finish()


func _on_area_entered(area: Area2D) -> void:
	var hurtbox := area as Hurtbox
	# One projectile damages a target once, even if it overlaps it again.
	if not hurtbox or _done or hurtbox in _hits:
		return
	_hits.append(hurtbox)
	var info := attack.roll(direction)
	if not hurtbox.receive_hit(info):
		return
	hit.emit(hurtbox, info)
	Burst.spawn(get_parent(), global_position, 6.0, Color.WHITE, 0.15)
	if pierce <= 0:
		_finish(hurtbox)
	else:
		pierce -= 1


func _finish(direct: Hurtbox = null) -> void:
	if _done:
		return
	_done = true
	ended.emit(global_position, direct)
	queue_free()
