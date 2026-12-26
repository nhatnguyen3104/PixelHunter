class_name AimIndicator
extends Node2D
## Shows the auto-aim target, or the aim line while aiming by hand.

var _aim: AimController


func _ready() -> void:
	z_index = 1
	set_process(false)


func setup(aim: AimController) -> void:
	_aim = aim
	set_process(true)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not _aim:
		return
	if _aim.mode == AimController.Mode.MANUAL:
		var origin := _aim.global_position + Vector2(0, -8)
		for i in range(2, 8):
			draw_rect(Rect2(origin + _aim.direction * i * 8.0 - Vector2.ONE, Vector2(2, 2)), Color(1, 0.8, 0.3, 0.7))
	elif is_instance_valid(_aim.target):
		var at := _aim.target.global_position
		draw_arc(at, 9.0, 0.0, TAU, 16, Color(0.4, 0.9, 1.0, 0.8))
