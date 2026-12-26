class_name ResultScreen
extends Control
## End-of-run screen.

signal home_pressed
signal retry_pressed
signal next_pressed

## Set both before adding to the tree.
var summary: RunSummary
var has_next := false


func _ready() -> void:
	var title := "RUN OVER"
	if summary.victory:
		title = "VICTORY"
	var box := MenuUi.column(self, title)
	var lines := PackedStringArray([
		"Survival time %s" % summary.time_text(),
		"Enemies defeated %d" % summary.kills,
		"Highest level %d" % summary.level,
		"Elites %d   Bosses %d" % [summary.elites, summary.bosses],
		"Coins earned %d" % summary.coins,
	])
	if summary.endless:
		lines.append("Best time %s%s" % [RunSummary.format_time(summary.best_time),
				"  NEW!" if summary.new_record else ""])
	MenuUi.label(box, "\n".join(lines))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 12)
	box.add_child(row)
	var focus := MenuUi.button(row, "Retry", retry_pressed.emit)
	if has_next:
		focus = MenuUi.button(row, "Next stage", next_pressed.emit)
	MenuUi.button(row, "Home", home_pressed.emit)
	focus.grab_focus()
