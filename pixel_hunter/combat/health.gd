class_name Health
extends Node
## Hit points for anything that can be damaged.

signal changed(current: int, maximum: int)
signal damaged(amount: int)
signal depleted

@export_range(1, 9999) var max_health := 100

var current: int


func _ready() -> void:
	current = max_health


func is_depleted() -> bool:
	return current <= 0


func take_damage(amount: int) -> void:
	if amount <= 0 or is_depleted():
		return
	current = maxi(current - amount, 0)
	changed.emit(current, max_health)
	damaged.emit(amount)
	if is_depleted():
		depleted.emit()


## Raises the maximum and heals by the same amount.
func raise_max(amount: int) -> void:
	if amount <= 0 or is_depleted():
		return
	max_health += amount
	current += amount
	changed.emit(current, max_health)


## Restores full health, reviving if depleted.
func reset() -> void:
	current = max_health
	changed.emit(current, max_health)


## Does not revive: a depleted Health stays depleted.
func heal(amount: int) -> void:
	if amount <= 0 or is_depleted():
		return
	current = mini(current + amount, max_health)
	changed.emit(current, max_health)
