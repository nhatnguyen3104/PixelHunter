class_name PlayerInput
extends Node
## Turns input actions into player intent. Knows nothing about gameplay.
## Gameplay reads this node; it never reads keys, mouse or touch itself.

signal attack_pressed
signal attack_released
signal skill_pressed
signal pause_pressed

var _aim_held := false


## Direction with length 0..1, from keys, stick or the touch joystick.
## The joystick presses the same move actions, so there is one path for all.
func get_move_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


## A touch aim control reports being held, even before it has been dragged.
func set_aim_held(held: bool) -> void:
	_aim_held = held


## True while the aim joystick is held or a gamepad's right stick is pushed.
func is_aiming() -> bool:
	return _aim_held or not get_aim_vector().is_zero_approx()


func get_aim_vector() -> Vector2:
	return Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")


func _unhandled_input(event: InputEvent) -> void:
	# Android turns touches into fake mouse clicks so that buttons work.
	# Ignore them here, or every tap on the screen would attack.
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return

	if event.is_action_pressed(&"attack"):
		attack_pressed.emit()
	elif event.is_action_released(&"attack"):
		attack_released.emit()
	elif event.is_action_pressed(&"skill"):
		skill_pressed.emit()
	elif event.is_action_pressed(&"pause"):
		pause_pressed.emit()
