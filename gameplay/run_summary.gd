class_name RunSummary
extends RefCounted
## What happened in one run.

var seconds := 0.0
var level := 1
var kills := 0
var elites := 0
var bosses := 0
var coins := 0
var victory := false
var endless := false
var best_time := 0.0
var new_record := false


static func format_time(value: float) -> String:
	@warning_ignore("integer_division")
	return "%d:%02d" % [int(value) / 60, int(value) % 60]


func time_text() -> String:
	return format_time(seconds)
