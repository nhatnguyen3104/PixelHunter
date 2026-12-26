class_name ContactDamage
extends Area2D
## Hits any Hurtbox it touches, repeatedly. Physics runs only while touching.

@export var attack: AttackStats
## Seconds between hits on something that stays in contact.
@export_range(0.05, 10.0) var interval := 0.8

var _touching: Array[Area2D] = []
var _cooldown := 0.0


func _ready() -> void:
	set_physics_process(false)
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		_touching.append(area)
		set_physics_process(true)


func _on_area_exited(area: Area2D) -> void:
	_touching.erase(area)


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	if _touching.is_empty():
		set_physics_process(false)
		return
	for area in _touching:
		var hurtbox := area as Hurtbox
		if hurtbox.receive_hit(attack.roll(hurtbox.global_position - global_position)):
			_cooldown = interval
