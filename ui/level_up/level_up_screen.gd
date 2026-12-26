class_name LevelUpScreen
extends CanvasLayer
## Shows upgrade cards and reports the one picked. Applies nothing itself.

signal chosen(index: int)

## Cards ignore input briefly, so a tap meant for the game picks nothing.
const INPUT_DELAY := 0.4
const RARITY_COLORS: Array[Color] = [Color(0.85, 0.85, 0.9), Color(0.4, 0.7, 1.0), Color(0.85, 0.5, 1.0)]

var _tween: Tween

@onready var _cards: Array[Node] = %Cards.get_children()


func _ready() -> void:
	hide()
	for i in _cards.size():
		(_cards[i] as Button).pressed.connect(chosen.emit.bind(i))


func open(choices: Array[UpgradeChoice]) -> void:
	for i in _cards.size():
		var card := _cards[i] as Button
		card.visible = i < choices.size()
		card.disabled = true
		if card.visible:
			var choice := choices[i]
			card.text = "%s\n\n%s\n\n%s" % [Upgrade.Rarity.keys()[choice.rarity],
					choice.upgrade.title, choice.upgrade.describe(choice.rarity)]
			for color_name: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
				card.add_theme_color_override(color_name, RARITY_COLORS[choice.rarity])
	show()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(INPUT_DELAY)
	_tween.tween_callback(_enable)


func close() -> void:
	hide()


func _enable() -> void:
	for card: Button in _cards:
		card.disabled = false
	(_cards[0] as Button).grab_focus()
