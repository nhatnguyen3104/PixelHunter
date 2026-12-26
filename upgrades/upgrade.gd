class_name Upgrade
extends Resource
## One in-run upgrade. Data only: it adds an amount to one run stat.

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }
enum Category { OFFENSIVE, DEFENSIVE, MOBILITY, ELEMENTAL }
## Order matters: .tres files store the number. Only add at the end.
enum Stat {
	DAMAGE, ATTACK_SPEED, MAX_HP, MOVE_SPEED, CRIT_CHANCE, CRIT_DAMAGE,
	PROJECTILES, PIERCE, DEFENSE, REGEN, DAMAGE_REDUCTION, DODGE,
	FROST, FIRE, POISON, LIGHTNING, BLAST_RADIUS,
}

## Unique. Used for level counting and to avoid duplicate choices.
@export var id: StringName
@export var title := ""
## "{value}" is replaced by the amount for the rolled rarity.
@export var description := ""
@export var icon: Texture2D
@export var category := Category.OFFENSIVE
@export var stat := Stat.DAMAGE
## Amount for Common, Rare, Epic and Legendary.
@export var amounts := PackedFloat32Array([0.1, 0.15, 0.22, 0.32])
## Show amounts as percentages.
@export var is_percent := true
## 0 means no limit.
@export_range(0, 99) var max_stacks := 0
## WeaponData.weapon_name values that may be offered this. Empty means all.
@export var weapons: PackedStringArray


func fits(weapon_name: String) -> bool:
	return weapons.is_empty() or weapon_name in weapons


func amount_for(rarity: Rarity) -> float:
	return amounts[mini(rarity, amounts.size() - 1)]


func describe(rarity: Rarity) -> String:
	var amount := amount_for(rarity)
	var text := str(snappedf(amount, 0.1)).trim_suffix(".0")
	if is_percent:
		text = "%d%%" % roundi(amount * 100.0)
	return description.replace("{value}", text)


func apply(player: Player, rarity: Rarity) -> void:
	player.run_stats.add(stat, amount_for(rarity))
	player.refresh_stats()
