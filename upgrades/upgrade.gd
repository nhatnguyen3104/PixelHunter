class_name Upgrade
extends Resource
## One in-run upgrade. Data only, plus how it applies to a player.
## Weapon-specific upgrades can extend this and override apply().

enum Rarity { COMMON, RARE, EPIC }
enum Stat { DAMAGE, ATTACK_SPEED, MAX_HP, MOVE_SPEED, CRIT_CHANCE }

## Unique. Used for stack counting and to avoid duplicate choices.
@export var id: StringName
@export var title := ""
## "{value}" is replaced by the amount for the rolled rarity.
@export var description := ""
@export var stat := Stat.DAMAGE
## Amount for Common, Rare and Epic.
@export var amounts := PackedFloat32Array([0.1, 0.2, 0.3])
## Show amounts as percentages.
@export var is_percent := true
## 0 means no limit.
@export_range(0, 99) var max_stacks := 0


func amount_for(rarity: Rarity) -> float:
	return amounts[mini(rarity, amounts.size() - 1)]


func describe(rarity: Rarity) -> String:
	var amount := amount_for(rarity)
	var text := "%d%%" % roundi(amount * 100.0) if is_percent else str(roundi(amount))
	return description.replace("{value}", text)


func apply(player: Player, rarity: Rarity) -> void:
	var amount := amount_for(rarity)
	match stat:
		Stat.DAMAGE:
			if player.weapon:
				player.weapon.attack.damage_multiplier += amount
		Stat.ATTACK_SPEED:
			if player.weapon:
				player.weapon.attack_speed *= 1.0 + amount
		Stat.MAX_HP:
			player.health.raise_max(roundi(amount))
		Stat.MOVE_SPEED:
			player.move_speed *= 1.0 + amount
		Stat.CRIT_CHANCE:
			if player.weapon:
				player.weapon.attack.crit_chance = minf(player.weapon.attack.crit_chance + amount, 1.0)
