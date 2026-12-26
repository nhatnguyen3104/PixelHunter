class_name Experience
extends Node
## In-run XP and level. Resets with every run.

signal changed(xp: int, needed: int, level: int)
## Emitted once per level gained, even when one pickup gives several.
signal leveled_up(level: int)

## XP for level n -> n+1 is base + linear*(n-1) + quadratic*(n-1)^2.
@export_range(1, 999) var base_xp := 5
@export_range(0, 999) var linear_growth := 4
@export_range(0, 999) var quadratic_growth := 1

var level := 1
var xp := 0


func needed() -> int:
	var step := level - 1
	return base_xp + linear_growth * step + quadratic_growth * step * step


func add(amount: int) -> void:
	if amount <= 0:
		return
	xp += amount
	while xp >= needed():
		xp -= needed()
		level += 1
		leveled_up.emit(level)
	changed.emit(xp, needed(), level)
