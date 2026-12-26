class_name RunConfig
extends Resource
## Everything that makes one playable run differ from another.

@export var title := ""
@export var map: MapData
@export var spawn: SpawnConfig
## A still camera showing the whole arena, instead of following the player.
@export var fixed_camera := false


func is_complete(_summary: RunSummary) -> bool:
	return false


func objective_text(_summary: RunSummary) -> String:
	return ""


## Coins earned at the end, on top of those found in chests.
func reward_coins(_summary: RunSummary) -> int:
	return 0
