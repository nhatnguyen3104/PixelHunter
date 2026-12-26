class_name UpgradePool
extends Resource
## A list of upgrades. There is one general pool; each weapon may add its own.

@export var upgrades: Array[Upgrade] = []


## Picks up to `count` different upgrades that fit the weapon and are not maxed.
## `stacks` maps upgrade id to times taken.
static func roll(pools: Array[UpgradePool], count: int, stacks: Dictionary,
		table: RarityTable, weapon_name: String) -> Array[UpgradeChoice]:
	var available: Array[Upgrade] = []
	var weights: Array[float] = []
	var seen := {}
	for pool in pools:
		if not pool:
			continue
		for upgrade in pool.upgrades:
			var maxed: bool = upgrade.max_stacks > 0 and stacks.get(upgrade.id, 0) >= upgrade.max_stacks
			if maxed or seen.has(upgrade.id) or not upgrade.fits(weapon_name):
				continue
			seen[upgrade.id] = true
			available.append(upgrade)
			weights.append(1.0 if upgrade.weapons.is_empty() else table.weapon_bias)

	var random := RandomNumberGenerator.new()
	var choices: Array[UpgradeChoice] = []
	while choices.size() < count and not available.is_empty():
		var index := maxi(random.rand_weighted(PackedFloat32Array(weights)), 0)
		var rarity := maxi(random.rand_weighted(table.weights), 0)
		var choice := UpgradeChoice.new(available[index], rarity as Upgrade.Rarity)
		choice.level = stacks.get(choice.upgrade.id, 0)
		choice.color = table.colors[rarity]
		choices.append(choice)
		available.remove_at(index)
		weights.remove_at(index)
	return choices
