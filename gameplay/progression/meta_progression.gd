class_name MetaProgression
extends RefCounted
## Rules for permanent progress: loadout, upgrades, unlocks and rewards.
## SaveGame only stores; this decides.

const TABLE: RewardTable = preload("res://data/equipment/reward_table.tres")
## Same order as HomeScreen.WEAPON_NAMES. The first is always unlocked.
const WEAPON_IDS: Array[String] = ["bow", "mage_staff"]


static func is_weapon_unlocked(id: String) -> bool:
	return id == WEAPON_IDS[0] or SaveGame.has_weapon(id)


static func equipped_item(slot: EquipmentData.Slot) -> EquipmentData:
	var item := EquipmentCatalog.find(SaveGame.equipped(slot))
	if item and item.slot == slot and SaveGame.item_level(item.id) > 0:
		return item
	return null


## An item's stats at its owned level (level 1 if not owned).
static func item_stats(item: EquipmentData) -> Dictionary:
	var level := clampi(SaveGame.item_level(item.id), 1, TABLE.max_level)
	return item.stats_at(level, TABLE.level_growth)


## Bonuses of everything equipped. Built fresh each time, so they never stack.
static func loadout_stats() -> RunStats:
	var total := RunStats.new()
	for slot: int in EquipmentData.Slot.values():
		var item := equipped_item(slot as EquipmentData.Slot)
		if not item:
			continue
		var stats := item_stats(item)
		for stat: int in stats:
			total.add(stat as Upgrade.Stat, stats[stat])
	return total


static func equip(item: EquipmentData) -> void:
	if SaveGame.item_level(item.id) <= 0:
		return
	SaveGame.set_equipped(item.slot, item.id)
	SaveGame.commit()


static func unequip(slot: EquipmentData.Slot) -> void:
	SaveGame.set_equipped(slot, "")
	SaveGame.commit()


## x is gold, y is materials.
static func upgrade_cost(item: EquipmentData) -> Vector2i:
	var factor := SaveGame.item_level(item.id) * (item.rarity + 1)
	return Vector2i(TABLE.upgrade_gold, TABLE.upgrade_materials) * factor


static func can_upgrade(item: EquipmentData) -> bool:
	var level := SaveGame.item_level(item.id)
	var cost := upgrade_cost(item)
	return level > 0 and level < TABLE.max_level \
			and SaveGame.coins() >= cost.x and SaveGame.materials() >= cost.y


static func upgrade(item: EquipmentData) -> void:
	if not can_upgrade(item):
		return
	var cost := upgrade_cost(item)
	SaveGame.add_currency(-cost.x, -cost.y)
	SaveGame.set_item_level(item.id, SaveGame.item_level(item.id) + 1)
	SaveGame.commit()


## Adds materials, items and unlocks for a finished run. Call once, before
## SaveGame.record(), which marks the stage cleared and writes everything.
static func grant(config: RunConfig, summary: RunSummary) -> void:
	if config is StageData:
		if not summary.victory:
			return
		var id := (config as StageData).id
		var first := not SaveGame.is_cleared(id)
		summary.materials += TABLE.first_clear_materials if first else TABLE.replay_materials
		var fixed := EquipmentCatalog.find(TABLE.stage_items.get(id, ""))
		if fixed and SaveGame.item_level(fixed.id) == 0:
			_give(fixed, summary)
		elif randf() < TABLE.replay_drop_chance:
			_give(_random_item(), summary)
		var weapon: String = TABLE.stage_weapons.get(id, "")
		if weapon != "" and not is_weapon_unlocked(weapon):
			SaveGame.unlock_weapon(weapon)
			summary.unlocks.append("New weapon class unlocked!")
	elif config is EndlessData:
		summary.materials += summary.elites * TABLE.materials_per_elite \
				+ summary.bosses * TABLE.materials_per_boss
		for i in summary.bosses:
			if randf() < TABLE.boss_drop_chance:
				_give(_random_item(), summary)


static func _give(item: EquipmentData, summary: RunSummary) -> void:
	if not item:
		return
	if SaveGame.item_level(item.id) > 0:
		var extra := TABLE.duplicate_materials * (item.rarity + 1)
		summary.materials += extra
		summary.unlocks.append("Duplicate %s: +%d materials" % [item.display_name, extra])
	else:
		SaveGame.set_item_level(item.id, 1)
		summary.unlocks.append("New item: %s" % item.display_name)


static func _random_item() -> EquipmentData:
	var items := EquipmentCatalog.all()
	var weights := PackedFloat32Array()
	for item in items:
		# Split each rarity's weight among its items.
		var same := items.filter(func(other: EquipmentData) -> bool: return other.rarity == item.rarity)
		weights.append(TABLE.drop_weights[item.rarity] / same.size())
	var index := RandomNumberGenerator.new().rand_weighted(weights)
	return items[index] if index >= 0 else null
