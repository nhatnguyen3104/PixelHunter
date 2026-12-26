class_name SaveGame
extends RefCounted
## The one local save file. Later progression (equipment, settings) adds
## sections here rather than new files.

const PATH := "user://save.cfg"
const VERSION := 1

static var _file: ConfigFile


static func is_cleared(stage_id: String) -> bool:
	return _data().get_value("stages", stage_id, false)


static func coins() -> int:
	return _data().get_value("player", "coins", 0)


static func best_time() -> float:
	return _data().get_value("endless", "best_time", 0.0)


static func best_kills() -> int:
	return _data().get_value("endless", "best_kills", 0)


## Stores the outcome of a finished run and fills in its best-time fields.
static func record(config: RunConfig, summary: RunSummary) -> void:
	var data := _data()
	data.set_value("player", "coins", coins() + summary.coins)
	if config is StageData and summary.victory:
		data.set_value("stages", (config as StageData).id, true)
	elif config is EndlessData:
		summary.new_record = summary.seconds > best_time()
		data.set_value("endless", "best_time", maxf(summary.seconds, best_time()))
		data.set_value("endless", "best_kills", maxi(summary.kills, best_kills()))
		data.set_value("endless", "best_level",
				maxi(summary.level, data.get_value("endless", "best_level", 1)))
		summary.best_time = best_time()
	_write()


static func _data() -> ConfigFile:
	if not _file:
		_file = ConfigFile.new()
		if _file.load(PATH) != OK:
			_file = ConfigFile.new()
	return _file


# Written beside the save first, so a killed app cannot leave half a file.
static func _write() -> void:
	_file.set_value("meta", "version", VERSION)
	var temp := PATH + ".tmp"
	if _file.save(temp) != OK or DirAccess.rename_absolute(temp, PATH) != OK:
		push_warning("Could not write the save file.")
