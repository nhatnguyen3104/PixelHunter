class_name GameplayHud
extends CanvasLayer
## Displays run information and reports touch controls. No game rules here.

signal aim_held_changed(held: bool)
signal skill_pressed
signal pause_pressed

var _shown_second := -1
var _kills := 0


func _ready() -> void:
	$AimJoystick.pressed.connect(aim_held_changed.emit.bind(true))
	$AimJoystick.released.connect(func(_vector: Vector2) -> void: aim_held_changed.emit(false))
	%SkillButton.pressed.connect(skill_pressed.emit)
	%PauseButton.pressed.connect(pause_pressed.emit)
	(%PauseButton as SkillButton).show_state("II", 1.0)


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


func show_skill(title: String, ratio: float) -> void:
	(%SkillButton as SkillButton).show_state(title, ratio)


func show_boss(title: String, current: int, maximum: int) -> void:
	%BossName.text = title
	update_boss(current, maximum)
	%Boss.show()


func update_boss(current: int, maximum: int) -> void:
	%BossBar.max_value = maximum
	%BossBar.value = current


func hide_boss() -> void:
	%Boss.hide()


func show_objective(text: String) -> void:
	if %ObjectiveLabel.text != text:
		%ObjectiveLabel.text = text
