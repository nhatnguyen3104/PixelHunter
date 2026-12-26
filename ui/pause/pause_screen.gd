class_name PauseScreen
extends CanvasLayer
## Pause menu. Stays active while the game is paused.

signal retry_pressed
signal home_pressed

var _resume: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 11
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := MenuUi.column(self, "PAUSED")
	_resume = MenuUi.button(box, "Resume", close)
	MenuUi.button(box, "Retry", retry_pressed.emit)
	MenuUi.button(box, "Home", home_pressed.emit)
	hide()


func open() -> void:
	get_tree().paused = true
	show()
	_resume.grab_focus()


func close() -> void:
	hide()
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		close()
