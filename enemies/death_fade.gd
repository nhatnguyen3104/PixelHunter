class_name DeathFade
extends Sprite2D
## The body left for a moment after an enemy dies.


func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, ^"modulate:a", 0.0, 0.35)
	tween.tween_callback(queue_free)
