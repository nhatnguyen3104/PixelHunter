class_name ObjectiveData
extends Resource
## A stage goal. Progress is read from the run summary, so it holds no state.

enum Type { DEFEAT_ENEMIES, SURVIVE, DEFEAT_BOSS }

@export var type := Type.DEFEAT_ENEMIES
## Kills, seconds or bosses, depending on the type.
@export_range(1, 9999) var target := 20


func is_complete(summary: RunSummary) -> bool:
	return _progress(summary) >= target


func text(summary: RunSummary) -> String:
	var done := mini(_progress(summary), target)
	match type:
		Type.SURVIVE:
			return "Survive: %d s left" % (target - done)
		Type.DEFEAT_BOSS:
			return "Defeat the boss"
	return "Defeat enemies: %d / %d" % [done, target]


func _progress(summary: RunSummary) -> int:
	match type:
		Type.SURVIVE:
			return int(summary.seconds)
		Type.DEFEAT_BOSS:
			return summary.bosses
	return summary.kills
