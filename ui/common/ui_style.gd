class_name UiStyle
extends RefCounted
## One look for every button and bar, and safe-area insets for the HUD.


static func apply() -> void:
	var theme := ThemeDB.get_default_theme()
	var looks := {"normal": Color(0.16, 0.14, 0.22), "hover": Color(0.23, 0.2, 0.31),
			"pressed": Color(0.36, 0.27, 0.16), "disabled": Color(0.1, 0.1, 0.12)}
	for state: String in looks:
		var border := Color(0.3, 0.3, 0.34) if state == "disabled" else Color(0.72, 0.56, 0.27)
		theme.set_stylebox(state, "Button", _box(looks[state], border))
	var focus := _box(Color.TRANSPARENT, Color(1.0, 0.85, 0.4))
	theme.set_stylebox("focus", "Button", focus)


static func _box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(2)
	box.set_content_margin_all(6)
	box.anti_aliasing = false
	return box


## Pulls edge-anchored HUD controls inside notches and rounded corners.
static func inset(layer: CanvasLayer) -> void:
	if not OS.has_feature("mobile"):
		return
	var window := layer.get_window()
	var safe := DisplayServer.get_display_safe_area()
	var ratio := Vector2(window.content_scale_size) / Vector2(window.size)
	var low := Vector2(safe.position).max(Vector2.ZERO) * ratio
	var high := Vector2(window.size - safe.end).max(Vector2.ZERO) * ratio
	for child in layer.get_children():
		var c := child as Control
		if not c:
			continue
		for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var axis := 0 if side == SIDE_LEFT or side == SIDE_RIGHT else 1
			var anchor := c.get_anchor(side)
			var shift := low[axis] if anchor == 0.0 else (-high[axis] if anchor == 1.0 else 0.0)
			c.set_offset(side, c.get_offset(side) + shift)
