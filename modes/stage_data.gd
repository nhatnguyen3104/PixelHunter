class_name StageData
extends RunConfig
## One Adventure stage.

## Used in the save file. Never change it after release.
@export var id := ""
@export var objective: ObjectiveData
@export_range(0, 9999) var clear_coins := 50


func is_complete(summary: RunSummary) -> bool:
	return objective.is_complete(summary)


func objective_text(summary: RunSummary) -> String:
	return objective.text(summary)


## Replaying a cleared stage pays a quarter. Defeat pays nothing.
func reward_coins(summary: RunSummary) -> int:
	if not summary.victory:
		return 0
	@warning_ignore("integer_division")
	return clear_coins / 4 if SaveGame.is_cleared(id) else clear_coins
