class_name ArrowRain
extends Node2D
## One cast of Rain of Arrows. Holds the cast's state, since skills are shared.

var skill: RainOfArrowsSkill
var stats: AttackStats

var _timer := 0.25
var _waves_done := 0


func _ready() -> void:
	z_index = 1


func _physics_process(delta: float) -> void:
	_timer -= delta
	queue_redraw()
	if _timer > 0.0:
		return
	_timer += skill.wave_interval
	AreaDamage.apply(self, global_position, skill.radius, stats, AreaDamage.MASK_ENEMY)
	_waves_done += 1
	if _waves_done >= skill.waves:
		queue_free()


func _draw() -> void:
	draw_arc(Vector2.ZERO, skill.radius, 0.0, TAU, 32, Color(1.0, 0.85, 0.4, 0.7), 1.0)
	for i in 10:
		var point := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * skill.radius
		draw_line(point + Vector2(0, -14), point + Vector2(0, -6), Color(1.0, 0.95, 0.75), 1.0)
