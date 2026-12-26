class_name Chest
extends Area2D
## Treasure. Opens when the player's pickup range reaches it.

signal opened(coins: int)

const HEART := preload("res://gameplay/pickups/health_pickup.tscn")

var coins := 10
var heal := 20
var _open := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 32
	var shape := CircleShape2D.new()
	shape.radius = 4.0
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if _open or not area is PickupCollector:
		return
	_open = true
	queue_redraw()
	var heart: HealthPickup = HEART.instantiate()
	heart.value = heal
	heart.position = position + Vector2(0, 14)
	get_parent().add_child.call_deferred(heart)
	opened.emit(coins)


func _draw() -> void:
	draw_rect(Rect2(-7, -9, 14, 10), Color(0.45, 0.28, 0.12))
	if _open:
		draw_rect(Rect2(-6, -8, 12, 3), Color(0.1, 0.07, 0.05))
	else:
		draw_rect(Rect2(-7, -6, 14, 2), Color(0.95, 0.75, 0.2))
		draw_rect(Rect2(-1, -5, 2, 3), Color(0.95, 0.75, 0.2))
