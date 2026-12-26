class_name AreaDamage
extends RefCounted
## Hits every Hurtbox inside a circle, once. The one path for area attacks.

## Circles are given at ground level; hurtboxes sit a little higher.
const HIT_HEIGHT := Vector2(0, -8)
const MASK_PLAYER := 8
const MASK_ENEMY := 16


static func apply(context: Node2D, ground: Vector2, radius: float, stats: AttackStats,
		mask: int, exclude: Hurtbox = null) -> void:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, ground + HIT_HEIGHT)
	query.collision_mask = mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for result: Dictionary in context.get_world_2d().direct_space_state.intersect_shape(query, 48):
		var hurtbox := result["collider"] as Hurtbox
		if hurtbox and hurtbox != exclude:
			hurtbox.receive_hit(stats.roll(hurtbox.global_position - ground))
