extends Node2D
## Small bar above an enemy. Redraws only when health changes.

@export var health: Health


func _ready() -> void:
	health.changed.connect(queue_redraw.unbind(2))


func _draw() -> void:
	draw_rect(Rect2(-7, -20, 14, 2), Color.BLACK)
	var ratio := float(health.current) / health.max_health
	draw_rect(Rect2(-7, -20, 14.0 * ratio, 2), Color.GREEN)
