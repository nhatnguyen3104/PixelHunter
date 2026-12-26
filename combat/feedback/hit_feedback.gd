class_name HitFeedback
extends Node
## Shows that a hit landed: floating number and optional white flash.
## Purely visual; it changes no combat values.

@export var hurtbox: Hurtbox
## Optional. Needs a ShaderMaterial using hit_flash.gdshader.
@export var flash_target: CanvasItem
@export var number_color := Color.WHITE

var _tween: Tween


func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	if flash_target:
		# A tween needs the value to exist before it can animate it.
		_set_flash(0.0)


func _on_hit(info: DamageInfo, dealt: int) -> void:
	var body := hurtbox.get_parent() as Node2D
	# Added beside the body, so it survives if the body dies from this hit.
	DamageNumber.spawn(body.get_parent(), body.position + Vector2(0, -22), dealt,
			Color.YELLOW if info.is_critical else number_color, info.is_critical)
	if flash_target:
		if _tween:
			_tween.kill()
		_tween = create_tween()
		_tween.tween_method(_set_flash, 1.0, 0.0, 0.15)


func _set_flash(amount: float) -> void:
	(flash_target.material as ShaderMaterial).set_shader_parameter(&"amount", amount)
