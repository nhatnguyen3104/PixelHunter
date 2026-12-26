class_name Bow
extends Weapon
## The Archer's weapon: one arrow per attack.

@export var arrow_scene: PackedScene
@export_range(50.0, 600.0) var arrow_speed := 320.0
## Extra enemies each arrow passes through.
@export_range(0, 20) var arrow_pierce := 0

@onready var _pivot: Node2D = $Pivot


func _perform_attack(direction: Vector2) -> void:
	var arrow: Projectile = arrow_scene.instantiate()
	arrow.speed = arrow_speed
	arrow.lifetime = attack_range / arrow_speed
	arrow.pierce = arrow_pierce
	arrow.attack = attack
	add_child(arrow)
	arrow.launch(global_position, direction)


func _point_at(direction: Vector2) -> void:
	_pivot.rotation = direction.angle()
