class_name Gameplay
extends Node2D
## One run of any mode. Set `config` before adding it to the tree. Connects
## input, player, spawner, progression and HUD; they do not know each other.

signal run_finished(summary: RunSummary)
signal retry_requested
signal home_requested

const WEAPON := preload("res://weapons/weapon.tscn")
## Time to collect rewards after the objective is met.
const VICTORY_DELAY := 3.0

@export var config: RunConfig
## The weapon the player starts with.
@export var starting_weapon: WeaponData

var _summary := RunSummary.new()
var _finished := false
var _completing := false
var _boss: Enemy
var _pause: PauseScreen

@onready var _arena: Arena = $Arena
@onready var _player: Player = $Player
@onready var _hud: GameplayHud = $HUD
@onready var _input: PlayerInput = $PlayerInput
@onready var _experience: Experience = $Experience
@onready var _level_up: LevelUpController = $LevelUpController
@onready var _spawner: EnemySpawner = $EnemySpawner


func _ready() -> void:
	_summary.endless = config is EndlessData
	_arena.build(config.map)
	_player.position = config.map.player_spawn
	if starting_weapon:
		var weapon: Weapon = WEAPON.instantiate()
		weapon.data = starting_weapon
		_player.equip(weapon)
		_input.skill_pressed.connect(weapon.use_skill)
		_hud.skill_pressed.connect(weapon.use_skill)
	_setup_camera()
	get_viewport().size_changed.connect(_setup_camera)
	($AimIndicator as AimIndicator).setup(_player.aim)

	_hud.aim_held_changed.connect(_input.set_aim_held)
	_player.health.changed.connect(_hud.show_health)
	_experience.changed.connect(_hud.show_experience)
	_hud.show_health(_player.health.current, _player.health.max_health)
	_hud.show_experience(_experience.xp, _experience.needed(), _experience.level)
	_hud.show_progress(_summary)

	_level_up.setup(_player, _experience, $LevelUpScreen)
	_player.pickups.xp_collected.connect(_experience.add)
	_player.pickups.health_collected.connect(_player.health.heal)
	_player.died.connect(finish_run)
	_spawner.enemy_killed.connect(_on_enemy_killed)
	_spawner.boss_spawned.connect(_on_boss_spawned)
	_spawner.setup(_arena, _player, config.spawn)
	_spawn_treasures()

	# Added last, so it sees the pause input first.
	_pause = PauseScreen.new()
	add_child(_pause)
	_pause.retry_pressed.connect(retry_requested.emit)
	_pause.home_pressed.connect(home_requested.emit)
	_input.pause_pressed.connect(_pause_game)
	_hud.pause_pressed.connect(_pause_game)


func _notification(what: int) -> void:
	# Android: a call or app switch pauses the run.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _pause:
		_pause_game()


func _physics_process(delta: float) -> void:
	_player.move_direction = _input.get_move_vector()
	_player.aim.set_manual_input(_input.is_aiming(), _input.get_aim_vector())
	var alive := not _player.health.is_depleted()
	if alive and not _completing:
		_summary.seconds += delta
		if config.is_complete(_summary):
			_complete()
	_hud.show_progress(_summary)
	_hud.show_objective(config.objective_text(_summary))
	var weapon := _player.weapon
	if weapon and weapon.data.active_skill:
		_hud.show_skill(weapon.data.active_skill.skill_name, weapon.skill_ratio())


## Records and reports the run. Safe to call twice.
func finish_run() -> void:
	if _finished:
		return
	_finished = true
	_summary.level = _experience.level
	_summary.coins += config.reward_coins(_summary)
	SaveGame.record(config, _summary)
	run_finished.emit(_summary)


func _pause_game() -> void:
	# Not over a level-up panel, which has already paused the game.
	if not get_tree().paused and not _finished:
		_pause.open()


func _complete() -> void:
	_completing = true
	_summary.victory = true
	_hud.hide_boss()
	_spawner.stop_and_clear()
	# Nothing can hurt the player while collecting rewards.
	(_player.get_node(^"Hurtbox") as Hurtbox).set_deferred(&"monitorable", false)
	# A node tween, so it waits while a level-up or pause screen is open.
	var tween := create_tween()
	tween.tween_interval(VICTORY_DELAY)
	tween.tween_callback(finish_run)


func _spawn_treasures() -> void:
	for at in config.map.treasures:
		var chest := Chest.new()
		chest.position = at
		chest.opened.connect(func(coins: int) -> void: _summary.coins += coins)
		_arena.add_child(chest)


func _on_enemy_killed(enemy: Enemy) -> void:
	_summary.kills += 1
	if enemy.elite:
		_summary.elites += 1
	if enemy.data == config.spawn.boss:
		_summary.bosses += 1
	if enemy == _boss:
		_boss = null
		_hud.hide_boss()


func _on_boss_spawned(boss: Enemy) -> void:
	_boss = boss
	_hud.show_boss(boss.data.display_name, boss.health.current, boss.health.max_health)
	boss.health.changed.connect(_hud.update_boss)


func _setup_camera() -> void:
	var camera := _player.get_node(^"Camera2D") as Camera2D
	if config.fixed_camera:
		camera.top_level = true
		camera.global_position = Vector2.ZERO
	else:
		# A view larger than the map centres it instead of sticking to a side.
		var area := _arena.area()
		var size := area.size.max(get_viewport_rect().size)
		var bounds := Rect2(area.get_center() - size / 2.0, size)
		camera.limit_left = floori(bounds.position.x)
		camera.limit_top = floori(bounds.position.y)
		camera.limit_right = ceili(bounds.end.x)
		camera.limit_bottom = ceili(bounds.end.y)
		camera.limit_smoothed = true
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 10.0
	camera.reset_smoothing()
