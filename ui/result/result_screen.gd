class_name ResultScreen
extends Control
## End-of-run screen.

signal home_pressed


func show_summary(summary: RunSummary) -> void:
	%Summary.text = "Survived %s\nLevel %d\nKills %d" % [summary.time_text(), summary.level, summary.kills]


func _ready() -> void:
	%HomeButton.pressed.connect(home_pressed.emit)
	# Lets keyboard and gamepad activate the button.
	%HomeButton.grab_focus()
