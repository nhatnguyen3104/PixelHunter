class_name PlayerVisual
extends AnimatedSprite2D
## Picks the animation for a player state. Holds no game rules.

const ANIMATIONS := {
	Player.State.IDLE: &"idle",
	Player.State.MOVE: &"move",
	Player.State.ATTACK: &"attack",
	Player.State.HURT: &"hurt",
	Player.State.DEAD: &"death",
}


func show_state(state: Player.State) -> void:
	play(ANIMATIONS[state])


func face(horizontal: float) -> void:
	if not is_zero_approx(horizontal):
		flip_h = horizontal < 0.0
