extends Node2D
## Visual check for the rendering setup. Run this scene with F6.
## Not part of the game.

const SPRITE: Texture2D = preload("res://art/debug/pixel_check.png")
const MARKER := 8.0

@onready var _info: Label = $HUD/Info


func _ready() -> void:
	# Whole-number scales only, placed on whole-pixel positions.
	for i in 3:
		var sprite := Sprite2D.new()
		sprite.texture = SPRITE
		sprite.centered = false
		sprite.scale = Vector2.ONE * (i + 1)
		sprite.position = Vector2(32 + i * 80, 64)
		add_child(sprite)

	get_viewport().size_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var view := get_viewport_rect().size
	var window := Vector2(get_window().size)
	var scale_factor := get_viewport().get_screen_transform().get_scale().x
	_info.text = "window %dx%d  view %dx%d  scale x%s" % [
		window.x, window.y, view.x, view.y, scale_factor
	]
	print(_info.text)
	queue_redraw()


func _draw() -> void:
	# Green squares should sit exactly in the four corners of the screen.
	var far := get_viewport_rect().size - Vector2.ONE * MARKER
	for corner: Vector2 in [Vector2.ZERO, Vector2(far.x, 0), Vector2(0, far.y), far]:
		draw_rect(Rect2(corner, Vector2.ONE * MARKER), Color.GREEN)
