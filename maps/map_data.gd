class_name MapData
extends Resource
## One handcrafted map. Positions are in pixels, measured from the centre.

@export var size := Vector2(960, 640)
## Solid blocks: trees, rocks and ruins.
@export var obstacles: Array[Rect2] = []
## Decoration only: paths and clearings.
@export var paths: Array[Rect2] = []
## Marked ground where the boss appears. Zero size draws nothing.
@export var boss_arena := Rect2()
@export var player_spawn := Vector2.ZERO
@export var enemy_spawns := PackedVector2Array()
@export var treasures := PackedVector2Array()
@export var boss_spawn := Vector2.ZERO

@export_group("Colors")
@export var ground_color := Color(0.14, 0.22, 0.16)
@export var detail_color := Color(0.17, 0.26, 0.18)
@export var obstacle_color := Color(0.08, 0.35, 0.2)
