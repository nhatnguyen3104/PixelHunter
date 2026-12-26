class_name UpgradeChoice
extends RefCounted
## An upgrade offered at a rolled rarity.

var upgrade: Upgrade
var rarity := Upgrade.Rarity.COMMON


func _init(of_upgrade: Upgrade, of_rarity: Upgrade.Rarity) -> void:
	upgrade = of_upgrade
	rarity = of_rarity
