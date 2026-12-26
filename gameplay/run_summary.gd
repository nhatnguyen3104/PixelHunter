class_name RunSummary
extends RefCounted
## What happened in one run.

var seconds := 0.0
var level := 1
var kills := 0


func time_text() -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]
