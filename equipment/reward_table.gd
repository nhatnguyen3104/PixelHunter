class_name RewardTable
extends Resource
## Meta-economy balance in one place.

@export_group("Stages")
## Stage id -> item given for winning it, if not already owned.
@export var stage_items := {}
## Stage id -> weapon id unlocked by winning it.
@export var stage_weapons := {}
@export var first_clear_materials := 10
@export var replay_materials := 3
@export_range(0.0, 1.0) var replay_drop_chance := 0.25

@export_group("Endless")
@export var materials_per_elite := 1
@export var materials_per_boss := 5
@export_range(0.0, 1.0) var boss_drop_chance := 0.5

@export_group("Items")
## Drop weights: Common, Rare, Epic, Legendary.
@export var drop_weights := PackedFloat32Array([60.0, 28.0, 10.0, 2.0])
## A duplicate becomes this many materials, times (rarity + 1).
@export var duplicate_materials := 3
@export_range(1, 20) var max_level := 5
## Extra stats per level, as a fraction of level 1.
@export var level_growth := 0.15
## Upgrade cost, times current level and (rarity + 1).
@export var upgrade_gold := 50
@export var upgrade_materials := 2
