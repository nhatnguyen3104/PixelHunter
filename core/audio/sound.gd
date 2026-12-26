class_name Sound
extends Node
## Plays res://audio/<name>.ogg or .wav. Missing files are silent.

const VOICES := 8
const REPEAT_MS := 60

static var _node: Sound

var _voices: Array[AudioStreamPlayer] = []
var _music := AudioStreamPlayer.new()
var _last := {}
var _next := 0


func _ready() -> void:
	_node = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)
	_music.bus = &"Music"
	add_child(_music)
	_music.finished.connect(_music.play)
	set_volume("Music", SaveGame.volume("Music"))
	set_volume("SFX", SaveGame.volume("SFX"))
	_music.stream = _stream("music")
	if _music.stream:
		_music.play()
	get_tree().node_added.connect(_on_node_added)


static func play(id: String) -> void:
	if not _node:
		return
	var now := Time.get_ticks_msec()
	if now - int(_node._last.get(id, -REPEAT_MS)) < REPEAT_MS:
		return
	var stream := _node._stream(id)
	if not stream:
		return
	_node._last[id] = now
	var voice := _node._voices[_node._next]
	_node._next = (_node._next + 1) % VOICES
	voice.stream = stream
	voice.play()


static func set_volume(bus: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(index, value <= 0.0)


func _stream(id: String) -> AudioStream:
	for extension: String in ["ogg", "wav"]:
		var path := "res://audio/%s.%s" % [id, extension]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).pressed.connect(Sound.play.bind("ui_click"))


## Connects one run's events to sounds, without touching gameplay scripts.
static func hook_run(player: Player, experience: Experience, spawner: EnemySpawner,
		arena: Arena, screen: LevelUpScreen) -> void:
	if player.weapon:
		player.weapon.attacked.connect(Sound.play.bind("attack").unbind(1))
	player.health.damaged.connect(Sound.play.bind("player_hurt").unbind(1))
	experience.leveled_up.connect(func(_level: int) -> void:
		Sound.play("level_up")
		Burst.spawn(player.get_parent(), player.position, 36.0, Color(1.0, 0.85, 0.3), 0.5))
	screen.chosen.connect(Sound.play.bind("upgrade").unbind(1))
	spawner.boss_spawned.connect(Sound.play.bind("boss_warning").unbind(1))
	spawner.enemy_killed.connect(func(enemy: Enemy) -> void:
		Sound.play("boss_defeat" if enemy.data.stun_immune else "enemy_death"))
	arena.child_entered_tree.connect(func(child: Node) -> void:
		if child is Enemy:
			(child.get_node(^"Hurtbox") as Hurtbox).hit.connect(Sound.play.bind("hit").unbind(2)))
