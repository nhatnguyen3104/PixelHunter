extends Node
## Entry point. Owns the game flow:
## Home -> (Stage select | Equipment) -> Gameplay -> Result.
## Screens never load each other; they emit signals and Main decides what is next.

const HOME: PackedScene = preload("res://ui/home/home_screen.tscn")
const STAGES: PackedScene = preload("res://ui/stage_select/stage_select.tscn")
const GAMEPLAY: PackedScene = preload("res://gameplay/gameplay.tscn")
const RESULT: PackedScene = preload("res://ui/result/result_screen.tscn")
const ENDLESS: RunConfig = preload("res://data/modes/endless.tres")
# Held here so the saved preference stays applied to the shared resource.
const AIM: AimSettings = preload("res://data/aim_settings.tres")

var _screen: Node
var _weapon := 0
var _config: RunConfig


func _ready() -> void:
	AIM.preference = SaveGame.aim_preference() as AimSettings.Preference
	var saved := SaveGame.selected_weapon()
	if MetaProgression.is_weapon_unlocked(saved):
		_weapon = maxi(MetaProgression.WEAPON_IDS.find(saved), 0)
	_show_home()


func _notification(what: int) -> void:
	# Android back button or gesture.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _go_back() -> void:
	if _screen is HomeScreen:
		get_tree().quit()
	elif _screen is ResultScreen or _screen is StageSelect or _screen is EquipmentScreen:
		_show_home()
	elif _screen is Gameplay:
		# In a run, back pauses or resumes.
		for pressed in [true, false]:
			var event := InputEventAction.new()
			event.action = &"pause"
			event.pressed = pressed
			Input.parse_input_event(event)


func _show_home() -> void:
	var home: HomeScreen = HOME.instantiate()
	home.weapon_index = _weapon
	home.weapon_changed.connect(_select_weapon)
	home.adventure_pressed.connect(_show_stages, CONNECT_DEFERRED)
	home.endless_pressed.connect(_play.bind(ENDLESS), CONNECT_DEFERRED)
	home.equipment_pressed.connect(_show_equipment, CONNECT_DEFERRED)
	_change_screen(home)


func _select_weapon(index: int) -> void:
	_weapon = index
	SaveGame.set_selected_weapon(MetaProgression.WEAPON_IDS[index])


func _show_equipment() -> void:
	var screen := EquipmentScreen.new()
	screen.back_pressed.connect(_show_home, CONNECT_DEFERRED)
	_change_screen(screen)


func _show_stages() -> void:
	var select: StageSelect = STAGES.instantiate()
	select.back_pressed.connect(_show_home, CONNECT_DEFERRED)
	select.stage_chosen.connect(_play_stage, CONNECT_DEFERRED)
	_change_screen(select)


func _play_stage(index: int) -> void:
	_play(Campaign.stage(index))


# Every run is a fresh scene, so nothing carries over from the last one.
func _play(config: RunConfig) -> void:
	_config = config
	var gameplay: Gameplay = GAMEPLAY.instantiate()
	gameplay.config = config
	gameplay.starting_weapon = load("res://data/weapons/%s.tres" % MetaProgression.WEAPON_IDS[_weapon]) as WeaponData
	gameplay.run_finished.connect(_show_result, CONNECT_DEFERRED)
	gameplay.retry_requested.connect(_retry, CONNECT_DEFERRED)
	gameplay.home_requested.connect(_show_home, CONNECT_DEFERRED)
	_change_screen(gameplay)


func _retry() -> void:
	_play(_config)


func _show_result(summary: RunSummary) -> void:
	var result: ResultScreen = RESULT.instantiate()
	var next := Campaign.next_index(_config)
	result.summary = summary
	result.has_next = summary.victory and next >= 0
	result.home_pressed.connect(_show_home, CONNECT_DEFERRED)
	result.retry_pressed.connect(_retry, CONNECT_DEFERRED)
	result.next_pressed.connect(_play_stage.bind(next), CONNECT_DEFERRED)
	_change_screen(result)


func _change_screen(screen: Node) -> void:
	# A screen left while paused must not freeze the next one.
	get_tree().paused = false
	if _screen:
		remove_child(_screen)
		_screen.queue_free()
	_screen = screen
	add_child(_screen)
