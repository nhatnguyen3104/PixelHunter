class_name BossBehavior
extends EnemyBehavior
## Forest Guardian: melee swipe, root eruption at the player, and summons.
## Below half health (phase two) it attacks faster and erupts in more places.

enum { ROAM, MELEE, AREA }

@export_group("Melee")
@export_range(10.0, 200.0) var melee_radius := 48.0
@export_range(0.2, 3.0) var melee_windup := 0.8
@export_group("Area")
@export_range(10.0, 200.0) var area_radius := 36.0
@export_range(0.2, 3.0) var area_windup := 1.1
@export_group("Summon")
@export var minion: EnemyData
@export_range(1, 10) var minion_count := 3
@export_range(2.0, 60.0) var summon_interval := 12.0


func tick(enemy: Enemy, _delta: float) -> Vector2:
	if not enemy.enraged and enemy.health.current * 2 <= enemy.health.max_health:
		enemy.enrage()
	var haste := 0.65 if enemy.enraged else 1.0
	if enemy.phase != ROAM:
		if enemy.timer <= 0.0:
			var radius := melee_radius if enemy.phase == MELEE else area_radius
			for mark in enemy.marks:
				enemy.strike(mark, radius)
			enemy.phase = ROAM
			enemy.cooldown = enemy.data.attack_cooldown * haste
		return Vector2.ZERO
	if not enemy.has_target():
		return Vector2.ZERO
	if enemy.ability_cooldown <= 0.0:
		enemy.ability_cooldown = summon_interval * haste
		enemy.summon(minion, minion_count + (1 if enemy.enraged else 0))
	var to := enemy.to_target()
	if enemy.cooldown <= 0.0:
		if to.length() < melee_radius:
			enemy.phase = MELEE
			_mark(enemy, [enemy.position], melee_radius, melee_windup)
			return Vector2.ZERO
		if to.length() < 260.0:
			var centre := enemy.target.position
			var spots: Array[Vector2] = [centre]
			if enemy.enraged:
				var offset := Vector2.from_angle(randf() * TAU) * area_radius * 2.2
				spots.append_array([centre + offset, centre - offset])
			enemy.phase = AREA
			_mark(enemy, spots, area_radius, area_windup)
			return Vector2.ZERO
	return to.normalized() * enemy.data.move_speed


func _mark(enemy: Enemy, spots: Array, radius: float, windup: float) -> void:
	enemy.marks.assign(spots)
	enemy.timer = windup
	for spot in enemy.marks:
		enemy.warn_circle(spot, radius, windup)
