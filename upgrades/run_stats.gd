class_name RunStats
extends RefCounted
## Bonuses gathered in one run. Final values are always recalculated from the
## base values plus these totals, so nothing drifts and no data file changes.
## Picks of the same stat add together: two +10% give +20%.

var _totals := {}


func add(stat: Upgrade.Stat, amount: float) -> void:
	_totals[stat] = total(stat) + amount


func total(stat: Upgrade.Stat) -> float:
	return _totals.get(stat, 0.0)
