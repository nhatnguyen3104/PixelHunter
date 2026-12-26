class_name UpgradePool
extends Resource
## A list of upgrades. There is one general pool; each weapon may add its own.

@export var upgrades: Array[Upgrade] = []

static var _random := RandomNumberGenerator.new()


## Picks up to `count` different upgrades that are not maxed out.
## `stacks` maps upgrade id to times taken. `weights` is per rarity.
static func roll(pools: Array[UpgradePool], count: int, stacks: Dictionary,
		weights: PackedFloat32Array) -> Array[UpgradeChoice]:
	var available: Array[Upgrade] = []
	var seen := {}
	for pool in pools:
		if not pool:
			continue
		for upgrade in pool.upgrades:
			var maxed: bool = upgrade.max_stacks > 0 and stacks.get(upgrade.id, 0) >= upgrade.max_stacks
			if not maxed and not seen.has(upgrade.id):
				seen[upgrade.id] = true
				available.append(upgrade)
	available.shuffle()

	var choices: Array[UpgradeChoice] = []
	for upgrade in available.slice(0, count):
		var rarity := maxi(_random.rand_weighted(weights), 0)
		choices.append(UpgradeChoice.new(upgrade, rarity as Upgrade.Rarity))
	return choices
