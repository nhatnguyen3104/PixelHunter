class_name Campaign
extends RefCounted
## The Greenwood Forest stages, in order.

const STAGES: Array[String] = [
	"res://data/modes/stage_1.tres", "res://data/modes/stage_2.tres",
	"res://data/modes/stage_3.tres", "res://data/modes/stage_4.tres",
	"res://data/modes/stage_5.tres",
]


static func stage(index: int) -> StageData:
	return load(STAGES[index]) as StageData


static func is_unlocked(index: int) -> bool:
	return index == 0 or SaveGame.is_cleared(stage(index - 1).id)


## -1 if the config is not a stage or is the last one.
static func next_index(config: RunConfig) -> int:
	var index := STAGES.find(config.resource_path)
	return index + 1 if index >= 0 and index + 1 < STAGES.size() else -1
