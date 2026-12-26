class_name Arena
extends Node2D
## A walled rectangle with a few blocks, built from the lists below.
## Replace the drawing with tilemaps when there is art.

const WALL := 16.0
const AREA := Rect2(-480, -320, 960, 640)
const OBSTACLES: Array[Rect2] = [
	Rect2(-176, -96, 32, 32), Rect2(112, 64, 64, 24), Rect2(-288, 144, 80, 24),
	Rect2(208, -192, 32, 64), Rect2(-32, -224, 64, 24),
]


func _ready() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	for rect in _walls() + OBSTACLES:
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


## True if a circle at `point` is inside the walls and clear of every block.
func is_free(point: Vector2, radius: float) -> bool:
	if not AREA.grow(-WALL - radius).has_point(point):
		return false
	for rect in OBSTACLES:
		if rect.grow(radius).has_point(point):
			return false
	return true


func random_point() -> Vector2:
	var inner := AREA.grow(-WALL)
	return Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y))


func _walls() -> Array[Rect2]:
	return [
		Rect2(AREA.position.x, AREA.position.y, AREA.size.x, WALL),
		Rect2(AREA.position.x, AREA.end.y - WALL, AREA.size.x, WALL),
		Rect2(AREA.position.x, AREA.position.y, WALL, AREA.size.y),
		Rect2(AREA.end.x - WALL, AREA.position.y, WALL, AREA.size.y),
	]


func _draw_ground(ground: Node2D) -> void:
	ground.draw_rect(AREA, Color(0.16, 0.18, 0.24))
	for x in range(int(AREA.position.x), int(AREA.end.x), 32):
		for y in range(int(AREA.position.y), int(AREA.end.y), 32):
			ground.draw_rect(Rect2(x, y, 16, 16), Color(0.18, 0.2, 0.27))
	for rect in _walls() + OBSTACLES:
		ground.draw_rect(rect, Color(0.38, 0.4, 0.5))
