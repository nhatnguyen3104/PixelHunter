class_name EquipmentCatalog
extends RefCounted
## Every item in the game. Listed by hand, because scanning res:// folders is
## unreliable in exported builds.

const FOLDER := "res://data/equipment/"
const IDS: Array[String] = [
	"hunter_grip", "quickdraw_charm", "ember_core",
	"leather_cap", "keen_hood", "frost_crown",
	"padded_vest", "ranger_mail", "guardian_bark",
	"worn_boots", "swift_boots", "storm_treads",
]

static var _items: Dictionary = {}


static func all() -> Array[EquipmentData]:
	var result: Array[EquipmentData] = []
	for id in IDS:
		var item := find(id)
		if item:
			result.append(item)
	return result


## Null for unknown ids, such as an item removed in an update.
static func find(id: String) -> EquipmentData:
	if not id in IDS:
		return null
	if not _items.has(id):
		_items[id] = load(FOLDER + id + ".tres") as EquipmentData
	return _items[id]
