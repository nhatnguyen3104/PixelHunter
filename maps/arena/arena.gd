class_name Arena
extends Node2D
## Builds a walled map from MapData. Replace the drawing with tilemaps when
## there is art.

const WALL := 16.0
## Scenery drawn past the walls, so wide screens never show a bare background.
const OUTSIDE := 400.0

var map: MapData


func build(map_data: MapData) -> void:
	map = map_data
	var body := StaticBody2D.new()
	add_child(body)
	for rect in _walls() + map.obstacles:
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		var collision := CollisionShape2D.new()
		collision.shape = shape
		collision.position = rect.get_center()
		body.add_child(collision)
	# Drawn on a lower layer, so it never covers characters when Y-sorting.
	var ground := Node2D.new()
	ground.z_index = -1
	ground.draw.connect(_draw_ground.bind(ground))
	add_child(ground)


func area() -> Rect2:
	return Rect2(-map.size / 2.0, map.size)


## True if a circle at `point` is inside the walls and clear of every block.
func is_free(point: Vector2, radius: float) -> bool:
	if not area().grow(-WALL - radius).has_point(point):
		return false
	for rect in map.obstacles:
		if rect.grow(radius).has_point(point):
			return false
	return true


func random_point() -> Vector2:
	var inner := area().grow(-WALL)
	return Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y))


func _walls() -> Array[Rect2]:
	var a := area()
	return [
		Rect2(a.position.x, a.position.y, a.size.x, WALL),
		Rect2(a.position.x, a.end.y - WALL, a.size.x, WALL),
		Rect2(a.position.x, a.position.y, WALL, a.size.y),
		Rect2(a.end.x - WALL, a.position.y, WALL, a.size.y),
	]


func _draw_ground(ground: Node2D) -> void:
	var a := area()
	ground.draw_rect(a.grow(OUTSIDE), Color(0.05, 0.1, 0.07))
	ground.draw_rect(a, map.ground_color)
	for x in range(int(a.position.x), int(a.end.x), 32):
		for y in range(int(a.position.y), int(a.end.y), 32):
			ground.draw_rect(Rect2(x, y, 16, 16).intersection(a), map.detail_color)
	for rect in map.paths:
		ground.draw_rect(rect, Color(0.32, 0.26, 0.17))
	if map.boss_arena.has_area():
		ground.draw_rect(map.boss_arena, Color(0.25, 0.2, 0.18))
		ground.draw_rect(map.boss_arena, Color(0.55, 0.3, 0.25), false, 2.0)
	for rect in _walls() + map.obstacles:
		ground.draw_rect(rect, map.obstacle_color)
		ground.draw_rect(rect.grow(-3.0), map.obstacle_color.lightened(0.15))
