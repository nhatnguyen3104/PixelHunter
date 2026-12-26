class_name Tutorial
extends CanvasLayer
## Short prompts that advance when the player does the thing. Skippable.

enum Step { MOVE, AUTO_AIM, MANUAL_AIM, XP, UPGRADE, SKILL }

var _player: Player
var _input: PlayerInput
var _step := Step.MOVE
var _held := 0.0
var _label := Label.new()
var _texts: Array[String] = []


func setup(player: Player, input: PlayerInput, experience: Experience,
		spawner: EnemySpawner, screen: LevelUpScreen, hud: GameplayHud) -> void:
	_player = player
	_input = input
	var mage := player.weapon and player.weapon.data.weapon_name == "Staff"
	_texts = [
		"Move with the left side of the screen.",
		"Stand near an enemy: you attack it automatically.",
		"Drag on the right side to aim yourself.",
		"Collect the blue gems to gain XP.",
		"Fill the XP bar, then pick an upgrade.",
		"Tap Arcane to blast and stun nearby enemies." if mage \
				else "Tap Rain to drop arrows on your target.",
	]
	spawner.enemy_killed.connect(func(_enemy: Enemy) -> void: _done(Step.AUTO_AIM))
	experience.changed.connect(func(_a: int, _b: int, _c: int) -> void: _done(Step.XP))
	screen.chosen.connect(func(_index: int) -> void: _done(Step.UPGRADE))
	hud.skill_pressed.connect(_done.bind(Step.SKILL))
	input.skill_pressed.connect(_done.bind(Step.SKILL))
	_show()


func _ready() -> void:
	layer = 5
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_label.offset_left = -130.0
	_label.offset_right = 130.0
	_label.offset_top = 56.0
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	var skip := SkillButton.new()
	skip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	skip.offset_left = 140.0
	skip.offset_right = 180.0
	skip.offset_top = 52.0
	skip.offset_bottom = 92.0
	add_child(skip)
	skip.show_state("Skip", 1.0)
	skip.pressed.connect(_finish)


func _physics_process(delta: float) -> void:
	if (_step == Step.MOVE and not _player.move_direction.is_zero_approx()) \
			or (_step == Step.MANUAL_AIM and _input.is_aiming()):
		_held += delta
		if _held >= 0.8:
			_done(_step)


# Only the current step counts, so every prompt gets read.
func _done(step: Step) -> void:
	if step != _step or is_queued_for_deletion():
		return
	_held = 0.0
	if _step == Step.SKILL:
		_finish()
		return
	_step = (_step + 1) as Step
	_show()


func _show() -> void:
	_label.text = "%d/%d  %s" % [_step + 1, _texts.size(), _texts[_step]]


func _finish() -> void:
	SaveGame.set_tutorial_done()
	queue_free()
