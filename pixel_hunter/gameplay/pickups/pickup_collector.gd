class_name PickupCollector
extends Area2D
## The player's pickup range. Pickups fly to it and report what they give.

signal xp_collected(amount: int)


func collect_xp(amount: int) -> void:
	xp_collected.emit(amount)
