class_name HealthPickup
extends XpGem
## A heart: restores `value` health.


func _deliver(collector: PickupCollector) -> void:
	collector.collect_health(value)


func _draw() -> void:
	var red := Color(0.95, 0.3, 0.35)
	draw_rect(Rect2(-4, -3, 3, 3), red)
	draw_rect(Rect2(1, -3, 3, 3), red)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(4, 0), Vector2(0, 4)]), red)
	draw_rect(Rect2(-1, -1, 2, 2), red)
