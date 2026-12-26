class_name HomeScreen
extends Control
## Title screen: pick a weapon and a mode.

signal adventure_pressed
signal endless_pressed
signal equipment_pressed
signal weapon_changed(index: int)

## Same order as MetaProgression.WEAPON_IDS.
const WEAPON_NAMES: Array[String] = ["Archer", "Mage"]

## Set before adding to the tree.
var weapon_index := 0


func _ready() -> void:
	var box := MenuUi.column(self, "PIXEL HUNTER")
	var weapon := Button.new()
	weapon.custom_minimum_size = Vector2(180, 40)
	weapon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	weapon.text = _weapon_text()
	weapon.pressed.connect(func() -> void:
		weapon_index = _next_unlocked()
		weapon.text = _weapon_text()
		weapon_changed.emit(weapon_index))
	box.add_child(weapon)
	MenuUi.button(box, "Adventure", adventure_pressed.emit).grab_focus()
	MenuUi.button(box, "Endless", endless_pressed.emit)
	MenuUi.button(box, "Equipment", equipment_pressed.emit)
	MenuUi.label(box, "Gold %d   Materials %d   Best %s" % [SaveGame.coins(),
			SaveGame.materials(), RunSummary.format_time(SaveGame.best_time())])


func _next_unlocked() -> int:
	for step in range(1, WEAPON_NAMES.size()):
		var index := (weapon_index + step) % WEAPON_NAMES.size()
		if MetaProgression.is_weapon_unlocked(MetaProgression.WEAPON_IDS[index]):
			return index
	return weapon_index


func _weapon_text() -> String:
	var text := "Weapon: %s" % WEAPON_NAMES[weapon_index]
	if not MetaProgression.is_weapon_unlocked("mage_staff"):
		text += " (Mage: win stage 2)"
	return text
