class_name Knockback
extends Node
## A push that fades out. The owning body adds `step()` to its velocity.

## 0 takes the full push, 1 cannot be moved.
@export_range(0.0, 1.0) var resistance := 0.0
## How fast the push fades, in pixels per second squared.
@export_range(1.0, 5000.0) var decay := 600.0

var velocity := Vector2.ZERO


func push(force: Vector2) -> void:
	velocity = force * (1.0 - resistance)


## Returns this frame's push and fades it.
func step(delta: float) -> Vector2:
	var current := velocity
	velocity = velocity.move_toward(Vector2.ZERO, decay * delta)
	return current
