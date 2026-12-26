class_name RarityTable
extends Resource
## Rarity balance in one place. Entries are Common, Rare, Epic, Legendary.
## The value of each rarity is in every Upgrade's `amounts`.

@export var weights := PackedFloat32Array([64.0, 24.0, 9.0, 3.0])
@export var colors := PackedColorArray([
	Color(0.85, 0.85, 0.9), Color(0.4, 0.7, 1.0), Color(0.85, 0.5, 1.0), Color(1.0, 0.7, 0.2),
])
## How much likelier a weapon-specific upgrade is than a universal one.
@export_range(1.0, 10.0) var weapon_bias := 2.0
