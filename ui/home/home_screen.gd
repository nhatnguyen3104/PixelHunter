class_name HomeScreen
extends Control
## Title screen: pick a weapon and a mode.

signal adventure_pressed
signal endless_pressed
signal weapon_changed(index: int)

const WEAPON_NAMES: Array[String] = ["Archer", "Mage"]

## Set before adding to the tree.
var weapon_index := 0


func _ready() -> void:
	var box := MenuUi.column(self, "PIXEL HUNTER")
	var weapon := Button.new()
	weapon.custom_minimum_size = Vector2(180, 40)
	weapon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	weapon.text = "Weapon: %s" % WEAPON_NAMES[weapon_index]
	weapon.pressed.connect(func() -> void:
		weapon_index = (weapon_index + 1) % WEAPON_NAMES.size()
		weapon.text = "Weapon: %s" % WEAPON_NAMES[weapon_index]
		weapon_changed.emit(weapon_index))
	box.add_child(weapon)
	MenuUi.button(box, "Adventure", adventure_pressed.emit).grab_focus()
	MenuUi.button(box, "Endless", endless_pressed.emit)
	MenuUi.label(box, "Coins %d   Best %s" % [SaveGame.coins(), RunSummary.format_time(SaveGame.best_time())])
