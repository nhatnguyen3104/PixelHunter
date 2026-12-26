class_name Burst
extends Node2D
## A short expanding ring: impacts, explosions and deaths.

var radius := 8.0
var color := Color.WHITE
var duration := 0.25

var _age := 0.0


static func spawn(parent: Node, at: Vector2, size: float, tint: Color, time := 0.25) -> void:
	var burst := Burst.new()
	burst.top_level = true
	burst.position = at
	burst.radius = size
	burst.color = tint
	burst.duration = time
	burst.z_index = 1
	parent.add_child.call_deferred(burst)


func _process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var t := clampf(_age / duration, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius * t, Color(color, 0.3 * (1.0 - t)))
	draw_arc(Vector2.ZERO, radius * t, 0.0, TAU, 24, Color(color, 1.0 - t), 1.0)
