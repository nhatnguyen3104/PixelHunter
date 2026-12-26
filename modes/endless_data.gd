class_name EndlessData
extends RunConfig
## Survival with no end.

@export var coins_per_kill := 0.2
@export var coins_per_elite := 10
@export var coins_per_boss := 50


func reward_coins(summary: RunSummary) -> int:
	return int(summary.kills * coins_per_kill) + summary.elites * coins_per_elite \
			+ summary.bosses * coins_per_boss
