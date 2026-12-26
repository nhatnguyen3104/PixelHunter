class_name SkillButton
extends Control
## Touch button for the active skill. Reads touches itself, because a normal
## Button ignores a second finger while the other is on the joystick.

signal pressed

var _title := ""
var _ratio := 1.0


func show_state(title: String, ratio: float) -> void:
	# Redraw only when something visible changes.
	var stepped := snappedf(ratio, 0.02) if ratio < 1.0 else 1.0
	if title == _title and stepped == _ratio:
		return
	_title = title
	_ratio = stepped
	visible = true
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var touch := event as InputEventScreenTouch
	var mouse := event as InputEventMouseButton
	if touch and touch.pressed and get_global_rect().has_point(touch.position):
		pressed.emit()
		get_viewport().set_input_as_handled()
	elif mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT \
			and get_global_rect().has_point(mouse.position):
		# Touches also arrive as emulated clicks, which must not fire twice.
		if mouse.device != InputEvent.DEVICE_ID_EMULATION:
			pressed.emit()
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var centre := size / 2.0
	var radius := minf(size.x, size.y) / 2.0
	var ready_now := _ratio >= 1.0
	draw_circle(centre, radius, Color(0, 0, 0, 0.45))
	if not ready_now:
		draw_arc(centre, radius - 3.0, -PI / 2.0, -PI / 2.0 + TAU * _ratio, 32, Color(0.7, 0.7, 0.8), 4.0)
	draw_arc(centre, radius, 0.0, TAU, 32, Color(1, 0.82, 0.2) if ready_now else Color(1, 1, 1, 0.35), 2.0)
	var font := get_theme_default_font()
	draw_string(font, Vector2(0, centre.y + 4), _title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 12,
			Color.WHITE if ready_now else Color(1, 1, 1, 0.5))
