class_name SquadData
extends Resource
## A group that arrives together, to force different tactics.

## Seconds into the run before this squad can appear.
@export_range(0.0, 3600.0) var unlock_time := 0.0
@export var members: Array[EnemyData] = []
