class_name LevelUpScreen
extends CanvasLayer
## Shows upgrade cards and reports the one picked. Applies nothing itself.

signal chosen(index: int)

## Cards ignore input briefly, so a tap meant for the game picks nothing.
const INPUT_DELAY := 0.4

var _tween: Tween

@onready var _cards: Array[Node] = %Cards.get_children()


func _ready() -> void:
	hide()
	for i in _cards.size():
		var card := _cards[i] as Button
		card.pressed.connect(chosen.emit.bind(i))
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.add_theme_font_size_override(&"font_size", 12)


func open(choices: Array[UpgradeChoice]) -> void:
	for i in _cards.size():
		var card := _cards[i] as Button
		card.visible = i < choices.size()
		card.disabled = true
		if not card.visible:
			continue
		var choice := choices[i]
		var upgrade := choice.upgrade
		var levels := "Lv %d > %d" % [choice.level, choice.level + 1]
		if upgrade.max_stacks > 0:
			levels += " / %d" % upgrade.max_stacks
		card.icon = upgrade.icon
		card.text = "%s\n%s\n\n%s\n\n%s" % [Upgrade.Rarity.keys()[choice.rarity],
				upgrade.title, upgrade.describe(choice.rarity), levels]
		for color_name: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
			card.add_theme_color_override(color_name, choice.color)
	show()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(INPUT_DELAY)
	_tween.tween_callback(_enable)


func close() -> void:
	hide()


# Buttons only hear the first finger. This covers a second one, for a player
# whose other thumb is still down.
func _input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if not visible or not touch or not touch.pressed or touch.index == 0:
		return
	for i in _cards.size():
		var card := _cards[i] as Button
		if card.visible and not card.disabled and card.get_global_rect().has_point(touch.position):
			get_viewport().set_input_as_handled()
			chosen.emit(i)
			return


func _enable() -> void:
	for card: Button in _cards:
		card.disabled = false
	(_cards[0] as Button).grab_focus()
