extends Node
## Autoload. Fills the screen while keeping a whole-number pixel scale.
## Godot's integer scaling alone leaves black bars on some screen sizes.

const BASE_SIZE := Vector2i(640, 360)


func _ready() -> void:
	get_window().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var window := get_window()
	var fit := window.size / BASE_SIZE
	var pixel_scale := maxi(1, mini(fit.x, fit.y))
	var view := window.size / pixel_scale
	if window.content_scale_size != view:
		window.content_scale_size = view
