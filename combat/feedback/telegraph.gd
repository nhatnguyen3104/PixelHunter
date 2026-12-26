class_name Telegraph
extends Node2D
## Warning shape that fills up until the attack lands. Visual only: whoever
## attacks keeps the timing. Add it as a child of the attacker.

const FILL := Color(1.0, 0.25, 0.2, 0.25)
const EDGE := Color(1.0, 0.45, 0.3, 0.9)

var duration := 1.0
var radius := 0.0
## Line warnings: offset from the start, and width.
var line := Vector2.ZERO
var width := 0.0

var _age := 0.0


func _process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var t := clampf(_age / duration, 0.0, 1.0)
	if radius > 0.0:
		draw_circle(Vector2.ZERO, radius * t, FILL)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, EDGE, 1.0)
	else:
		draw_line(Vector2.ZERO, line, Color(FILL, 0.18), width)
		draw_line(Vector2.ZERO, line * t, FILL, width)
		var side := line.orthogonal().normalized() * width * 0.5
		draw_line(side, side + line, EDGE, 1.0)
		draw_line(-side, -side + line, EDGE, 1.0)
