class_name GameplayHud
extends CanvasLayer
## Displays run information and reports the aim joystick. No game rules here.

signal aim_held_changed(held: bool)

var _shown_second := -1
var _kills := 0


func _ready() -> void:
	$AimJoystick.pressed.connect(aim_held_changed.emit.bind(true))
	$AimJoystick.released.connect(func(_vector: Vector2) -> void: aim_held_changed.emit(false))


func show_health(current: int, maximum: int) -> void:
	%HealthBar.max_value = maximum
	%HealthBar.value = current
	%HealthLabel.text = "HP %d / %d" % [current, maximum]


func show_experience(xp: int, needed: int, level: int) -> void:
	%XpBar.max_value = needed
	%XpBar.value = xp
	%LevelLabel.text = "Lv %d" % level


func show_progress(summary: RunSummary) -> void:
	# Rebuild the text only when something visible changes.
	if int(summary.seconds) == _shown_second and summary.kills == _kills:
		return
	_shown_second = int(summary.seconds)
	_kills = summary.kills
	%ProgressLabel.text = "%s   Kills %d" % [summary.time_text(), summary.kills]
