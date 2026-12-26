class_name DamageNumber
extends Label
## A number that floats up and removes itself.


static func spawn(parent: Node, at: Vector2, value: int, color: Color, big: bool) -> void:
	var number := DamageNumber.new()
	number.text = "%d!" % value if big else str(value)
	number.size = Vector2(48, 16)
	number.position = (at - Vector2(24, 8)).round()
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.z_index = 10
	number.add_theme_color_override(&"font_color", color)
	number.add_theme_font_size_override(&"font_size", 16 if big else 10)
	parent.add_child(number)


func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, ^"position:y", position.y - 14.0, 0.5)
	tween.tween_callback(queue_free)
