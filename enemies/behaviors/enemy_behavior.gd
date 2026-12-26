class_name EnemyBehavior
extends Resource
## How an enemy moves and attacks. Shared between enemies, so all runtime state
## lives on the Enemy.


## Returns the velocity the enemy wants this frame.
func tick(_enemy: Enemy, _delta: float) -> Vector2:
	return Vector2.ZERO
