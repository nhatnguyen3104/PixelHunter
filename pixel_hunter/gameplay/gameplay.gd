class_name Gameplay
extends Node2D
## One run. Connects input, player, spawner, progression and HUD; they do not
## know about each other.

signal run_finished(summary: RunSummary)

const WEAPON := preload("res://weapons/weapon.tscn")

## The weapon the player starts with.
@export var starting_weapon: WeaponData

var _summary := RunSummary.new()

@onready var _arena: Arena = $Arena
@onready var _player: Player = $Player
@onready var _hud: GameplayHud = $HUD
@onready var _input: PlayerInput = $PlayerInput
@onready var _experience: Experience = $Experience
@onready var _level_up: LevelUpController = $LevelUpController
@onready var _spawner: EnemySpawner = $EnemySpawner


func _ready() -> void:
	if starting_weapon:
		var weapon: Weapon = WEAPON.instantiate()
		weapon.data = starting_weapon
		_player.equip(weapon)
		_input.skill_pressed.connect(weapon.use_skill)
	_limit_camera()
	($AimIndicator as AimIndicator).setup(_player.aim)

	_hud.aim_held_changed.connect(_input.set_aim_held)
	_player.health.changed.connect(_hud.show_health)
	_experience.changed.connect(_hud.show_experience)
	_hud.show_health(_player.health.current, _player.health.max_health)
	_hud.show_experience(_experience.xp, _experience.needed(), _experience.level)
	_hud.show_progress(_summary)

	_level_up.setup(_player, _experience, $LevelUpScreen)
	_player.pickups.xp_collected.connect(_experience.add)
	_player.died.connect(finish_run)
	_spawner.enemy_killed.connect(func() -> void: _summary.kills += 1)
	_spawner.setup(_arena, _player)


func _physics_process(delta: float) -> void:
	_player.move_direction = _input.get_move_vector()
	_player.aim.set_manual_input(_input.is_aiming(), _input.get_aim_vector())
	if not _player.health.is_depleted():
		_summary.seconds += delta
	_hud.show_progress(_summary)


func finish_run() -> void:
	_summary.level = _experience.level
	run_finished.emit(_summary)


func _limit_camera() -> void:
	var camera := _player.get_node(^"Camera2D") as Camera2D
	camera.limit_left = int(Arena.AREA.position.x)
	camera.limit_top = int(Arena.AREA.position.y)
	camera.limit_right = int(Arena.AREA.end.x)
	camera.limit_bottom = int(Arena.AREA.end.y)
