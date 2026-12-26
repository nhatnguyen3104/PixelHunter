class_name EnemyHealthBar
extends Node2D
## Small bar above an enemy. Redraws only when health changes.

@export var health: Health

var _y := -20.0
var _width := 14.0


func _ready() -> void:
	health.changed.connect(queue_redraw.unbind(2))


func configure(sprite_height: float, width: float) -> void:
	_y = -sprite_height - 4.0
	_width = width
	queue_redraw()


func _draw() -> void:
	# Hidden until hurt, to keep crowds readable.
	if health.current >= health.max_health:
		return
	draw_rect(Rect2(-_width / 2.0, _y, _width, 2), Color.BLACK)
	var ratio := float(health.current) / health.max_health
	draw_rect(Rect2(-_width / 2.0, _y, _width * ratio, 2), Color.GREEN)
