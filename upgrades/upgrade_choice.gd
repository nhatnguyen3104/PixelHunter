class_name UpgradeChoice
extends RefCounted
## An upgrade offered at a rolled rarity, with what a card needs to show.

var upgrade: Upgrade
var rarity := Upgrade.Rarity.COMMON
## Times already taken.
var level := 0
var color := Color.WHITE


func _init(of_upgrade: Upgrade, of_rarity: Upgrade.Rarity) -> void:
	upgrade = of_upgrade
	rarity = of_rarity
