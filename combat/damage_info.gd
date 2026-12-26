class_name DamageInfo
extends RefCounted
## One hit on its way to a target.

var amount := 0.0
var is_critical := false
var knockback := Vector2.ZERO
var element := AttackStats.Element.NONE
