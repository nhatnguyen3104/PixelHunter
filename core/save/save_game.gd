class_name SaveGame
extends RefCounted
## The one local save file. Storage only: game rules live in MetaProgression.
## Changes stay in memory until commit().

const PATH := "user://save.cfg"
const BACKUP := "user://save.cfg.bak"
const VERSION := 2

static var _file: ConfigFile


static func is_cleared(stage_id: String) -> bool:
	return _bool("stages", stage_id)


static func coins() -> int:
	return maxi(_int("player", "coins", 0), 0)


static func materials() -> int:
	return maxi(_int("player", "materials", 0), 0)


static func add_currency(gold: int, material: int) -> void:
	_data().set_value("player", "coins", maxi(coins() + gold, 0))
	_data().set_value("player", "materials", maxi(materials() + material, 0))


## 0 means not owned.
static func item_level(id: String) -> int:
	return maxi(_int("items", id, 0), 0)


static func set_item_level(id: String, level: int) -> void:
	_data().set_value("items", id, level)


static func equipped(slot: int) -> String:
	return _string("equipped", str(slot), "")


static func set_equipped(slot: int, id: String) -> void:
	_data().set_value("equipped", str(slot), id)


static func has_weapon(id: String) -> bool:
	return _bool("weapons", id)


static func unlock_weapon(id: String) -> void:
	_data().set_value("weapons", id, true)


static func selected_weapon() -> String:
	return _string("settings", "weapon", "bow")


static func set_selected_weapon(id: String) -> void:
	_data().set_value("settings", "weapon", id)
	commit()


## An AimSettings.Preference value.
static func aim_preference() -> int:
	return clampi(_int("settings", "aim", 0), 0, 2)


static func set_aim_preference(value: int) -> void:
	_data().set_value("settings", "aim", value)
	commit()


static func is_tutorial_done() -> bool:
	return _bool("player", "tutorial_done")


static func set_tutorial_done() -> void:
	_data().set_value("player", "tutorial_done", true)
	commit()


static func best_time() -> float:
	return _float("endless", "best_time", 0.0)


static func best_kills() -> int:
	return _int("endless", "best_kills", 0)


## Stores the outcome of a finished run and fills in its best-time fields.
static func record(config: RunConfig, summary: RunSummary) -> void:
	var data := _data()
	add_currency(summary.coins, summary.materials)
	if config is StageData and summary.victory:
		data.set_value("stages", (config as StageData).id, true)
	elif config is EndlessData:
		summary.new_record = summary.seconds > best_time()
		data.set_value("endless", "best_time", maxf(summary.seconds, best_time()))
		data.set_value("endless", "best_kills", maxi(summary.kills, best_kills()))
		data.set_value("endless", "best_level",
				maxi(summary.level, _int("endless", "best_level", 1)))
		summary.best_time = best_time()
	commit()


## Writes beside the save first, so a killed app cannot leave half a file, and
## keeps the previous save as a backup.
static func commit() -> void:
	_data().set_value("meta", "version", maxi(_int("meta", "version", VERSION), VERSION))
	var temp := PATH + ".tmp"
	if _file.save(temp) != OK:
		push_warning("Could not write the save file.")
		return
	if FileAccess.file_exists(PATH):
		DirAccess.copy_absolute(PATH, BACKUP)
	if DirAccess.rename_absolute(temp, PATH) != OK:
		push_warning("Could not replace the save file.")


static func _data() -> ConfigFile:
	if _file:
		return _file
	_file = _read(PATH)
	if not _file:
		# Set a damaged file aside, so it never overwrites the good backup.
		if FileAccess.file_exists(PATH):
			DirAccess.rename_absolute(PATH, PATH + ".corrupt")
		_file = _read(BACKUP)
	if not _file:
		_file = ConfigFile.new()
		_file.set_value("meta", "version", VERSION)
	_migrate(_file)
	return _file


## Null if missing or unreadable. An empty file loads "OK", so check the version.
static func _read(path: String) -> ConfigFile:
	if not FileAccess.file_exists(path):
		return null
	var file := ConfigFile.new()
	if file.load(path) != OK or not file.has_section_key("meta", "version"):
		return null
	return file


static func _migrate(file: ConfigFile) -> void:
	var version: Variant = file.get_value("meta", "version")
	if typeof(version) != TYPE_INT or version < 1:
		version = 1
	if version < 2:
		# Both classes were free in version 1. Nobody loses one.
		file.set_value("weapons", "mage_staff", true)
		file.set_value("meta", "version", 2)
	# Add later steps here, one "if version < N" each.


static func _value(section: String, key: String) -> Variant:
	var data := _data()
	return data.get_value(section, key) if data.has_section_key(section, key) else null


# Hand-edited or damaged values fall back instead of crashing.
static func _int(section: String, key: String, fallback: int) -> int:
	var value: Variant = _value(section, key)
	return int(value) if typeof(value) in [TYPE_INT, TYPE_FLOAT] else fallback


static func _float(section: String, key: String, fallback: float) -> float:
	var value: Variant = _value(section, key)
	return float(value) if typeof(value) in [TYPE_INT, TYPE_FLOAT] else fallback


static func _bool(section: String, key: String) -> bool:
	var value: Variant = _value(section, key)
	return value if typeof(value) == TYPE_BOOL else false


static func _string(section: String, key: String, fallback: String) -> String:
	var value: Variant = _value(section, key)
	return value if typeof(value) == TYPE_STRING else fallback
