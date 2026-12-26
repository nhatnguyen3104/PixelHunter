class_name XpGem
extends Area2D
## Waits on the ground, then flies to a PickupCollector that comes near.
## No per-frame work until then.

const ACCELERATION := 600.0
const PICKUP_DISTANCE := 6.0

var value := 1

var _target: PickupCollector
var _speed := 40.0


func _ready() -> void:
	set_physics_process(false)
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is PickupCollector and not _target:
		_target = area
		set_physics_process(true)


func _physics_process(delta: float) -> void:
	_speed += ACCELERATION * delta
	global_position = global_position.move_toward(_target.global_position, _speed * delta)
	if global_position.distance_to(_target.global_position) <= PICKUP_DISTANCE:
		_deliver(_target)
		set_physics_process(false)
		queue_free()


func _deliver(collector: PickupCollector) -> void:
	collector.collect_xp(value)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, -4), Vector2(3, 0), Vector2(0, 4), Vector2(-3, 0)]), Color(0.3, 0.85, 1.0))
	draw_rect(Rect2(-1, -2, 1, 2), Color.WHITE)
