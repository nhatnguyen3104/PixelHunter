class_name LevelUpController
extends Node
## Runs the level-up flow: pause, offer choices, apply the pick, resume.

const CHOICES := 3

@export var general_pool: UpgradePool
## Chance weights for Common, Rare, Epic.
@export var rarity_weights := PackedFloat32Array([70.0, 25.0, 5.0])

var _player: Player
var _screen: LevelUpScreen
var _stacks := {}
var _pending := 0
var _choices: Array[UpgradeChoice] = []


func setup(player: Player, experience: Experience, screen: LevelUpScreen) -> void:
	_player = player
	_screen = screen
	experience.leveled_up.connect(_on_leveled_up)
	screen.chosen.connect(_on_chosen)


func _on_leveled_up(_level: int) -> void:
	_pending += 1
	# Deferred, so pausing never happens in the middle of a physics callback.
	_offer.call_deferred()


func _offer() -> void:
	if _pending <= 0 or not _choices.is_empty() or _player.health.is_depleted():
		return
	var pools: Array[UpgradePool] = [general_pool]
	if _player.weapon:
		pools.append(_player.weapon.upgrade_pool)
	_choices = UpgradePool.roll(pools, CHOICES, _stacks, rarity_weights)
	if _choices.is_empty():
		_pending = 0
		get_tree().paused = false
		return
	get_tree().paused = true
	_screen.open(_choices)


func _on_chosen(index: int) -> void:
	if index < 0 or index >= _choices.size():
		return
	var choice := _choices[index]
	choice.upgrade.apply(_player, choice.rarity)
	_stacks[choice.upgrade.id] = _stacks.get(choice.upgrade.id, 0) + 1
	_choices = []
	_pending -= 1
	_screen.close()
	if _pending > 0:
		_offer()
	else:
		get_tree().paused = false


func _exit_tree() -> void:
	# Never leave the next screen paused.
	get_tree().paused = false
