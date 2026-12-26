class_name HomeScreen
extends Control
## Title screen.

signal play_pressed


func _ready() -> void:
	%PlayButton.pressed.connect(play_pressed.emit)
	# Lets keyboard and gamepad activate the button.
	%PlayButton.grab_focus()
