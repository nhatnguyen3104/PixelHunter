extends Node
## Entry point. Owns the game flow: Home -> Gameplay -> Result -> Home.
## Screens never load each other; they emit signals and Main decides what is next.

const HOME: PackedScene = preload("res://ui/home/home_screen.tscn")
const GAMEPLAY: PackedScene = preload("res://gameplay/gameplay.tscn")
const RESULT: PackedScene = preload("res://ui/result/result_screen.tscn")

var _screen: Node


func _ready() -> void:
	_show_home()


func _notification(what: int) -> void:
	# Android back button or gesture.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _go_back() -> void:
	if _screen is HomeScreen:
		get_tree().quit()
	elif _screen is ResultScreen:
		_show_home()
	elif _screen is Gameplay:
		# In a run, back means pause.
		for pressed in [true, false]:
			var event := InputEventAction.new()
			event.action = &"pause"
			event.pressed = pressed
			Input.parse_input_event(event)


func _show_home() -> void:
	var home: HomeScreen = _change_screen(HOME)
	home.play_pressed.connect(_show_gameplay, CONNECT_ONE_SHOT | CONNECT_DEFERRED)


func _show_gameplay() -> void:
	var gameplay: Gameplay = _change_screen(GAMEPLAY)
	gameplay.run_finished.connect(_show_result, CONNECT_ONE_SHOT | CONNECT_DEFERRED)


func _show_result(summary: RunSummary) -> void:
	var result: ResultScreen = _change_screen(RESULT)
	result.show_summary(summary)
	result.home_pressed.connect(_show_home, CONNECT_ONE_SHOT | CONNECT_DEFERRED)


func _change_screen(scene: PackedScene) -> Node:
	if _screen:
		remove_child(_screen)
		_screen.queue_free()
	_screen = scene.instantiate()
	add_child(_screen)
	return _screen
