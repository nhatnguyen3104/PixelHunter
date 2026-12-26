extends VirtualJoystick
## Godot's joystick, fixed so that `released` is also emitted when a touch is
## cut short by a resize, a pause or the app losing focus.

var _held := false


func _ready() -> void:
	pressed.connect(func() -> void: _held = true)
	released.connect(func(_vector: Vector2) -> void: _held = false)


func _notification(what: int) -> void:
	# A paused joystick would never see the finger lift either.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		# The built-in node resets itself (and releases its actions) on resize.
		notification(NOTIFICATION_RESIZED)
	elif what == NOTIFICATION_RESIZED and _held:
		released.emit(Vector2.ZERO)
