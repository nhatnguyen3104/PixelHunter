class_name StageSelect
extends Control
## Greenwood Forest stage list.

signal stage_chosen(index: int)
signal back_pressed


func _ready() -> void:
	var box := MenuUi.column(self, "GREENWOOD FOREST")
	for i in Campaign.STAGES.size():
		var stage := Campaign.stage(i)
		var state := " (done)" if SaveGame.is_cleared(stage.id) else ""
		var button := MenuUi.button(box, "%d. %s%s" % [i + 1, stage.title, state], stage_chosen.emit.bind(i))
		button.custom_minimum_size = Vector2(240, 36)
		if not Campaign.is_unlocked(i):
			button.disabled = true
			button.text = "%d. Locked" % (i + 1)
	var back := MenuUi.button(box, "Back", back_pressed.emit)
	back.grab_focus()
