class_name EquipmentData
extends Resource
## One piece of permanent gear. Read only at runtime: the owned level is in the
## save file.

enum Slot { WEAPON, HELMET, ARMOR, BOOTS }

## Used in the save file. Never change it after release.
@export var id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var icon: Texture2D
@export var slot := Slot.WEAPON
@export var rarity := Upgrade.Rarity.COMMON
## Upgrade.Stat -> amount at level 1. Elemental and dodge stats are the
## special effects.
@export var stats := {}


func stats_at(level: int, growth: float) -> Dictionary:
	var scaled := {}
	for stat: int in stats:
		var amount: float = stats[stat]
		scaled[stat] = amount * (1.0 + growth * (maxi(level, 1) - 1))
	return scaled
