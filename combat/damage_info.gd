class_name DamageInfo
extends RefCounted
## One hit on its way to a target.

var amount := 0.0
var is_critical := false
var knockback := Vector2.ZERO
var element := AttackStats.Element.NONE
var slow := 0.0
var slow_time := 0.0
var stun_time := 0.0
var burn_dps := 0.0
var poison_dps := 0.0
var chain_damage := 0.0
