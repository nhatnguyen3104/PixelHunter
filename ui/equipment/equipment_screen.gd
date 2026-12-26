class_name EquipmentScreen
extends Control
## Inventory and loadout. Plain layout; visual polish comes later.

signal back_pressed

const RARITIES: RarityTable = preload("res://data/upgrades/rarity_table.tres")
const SLOT_NAMES: Array[String] = ["Weapon", "Helmet", "Armor", "Boots"]
## Indexed by Upgrade.Stat.
const STAT_NAMES: Array[String] = [
	"Damage", "Attack speed", "Max HP", "Move speed", "Crit chance", "Crit damage",
	"Projectiles", "Pierce", "Defense", "HP regen", "Damage reduction", "Dodge",
	"Frost slow", "Fire burn", "Poison", "Lightning", "Blast radius",
]
const FLAT_STATS: Array[int] = [
	Upgrade.Stat.MAX_HP, Upgrade.Stat.PROJECTILES, Upgrade.Stat.PIERCE,
	Upgrade.Stat.DEFENSE, Upgrade.Stat.REGEN, Upgrade.Stat.BLAST_RADIUS,
]

var _slot := EquipmentData.Slot.WEAPON
var _selected: EquipmentData


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_selected = MetaProgression.equipped_item(_slot)
	_rebuild()


func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 16)
	add_child(margin)
	var root := VBoxContainer.new()
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back := _button(header, "Back", back_pressed.emit)
	var money := MenuUi.label(header, "Gold %d   Materials %d" % [SaveGame.coins(), SaveGame.materials()])
	money.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var tabs := HBoxContainer.new()
	root.add_child(tabs)
	for slot: int in EquipmentData.Slot.values():
		var tab := _button(tabs, SLOT_NAMES[slot], _show_slot.bind(slot))
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.toggle_mode = true
		tab.button_pressed = slot == _slot

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 16)
	root.add_child(body)
	_build_list(body)
	_build_details(body)
	back.grab_focus()


func _build_list(parent: Node) -> void:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(240, 0)
	parent.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var equipped := MetaProgression.equipped_item(_slot)
	for item in EquipmentCatalog.all():
		var level := SaveGame.item_level(item.id)
		if item.slot != _slot or level <= 0:
			continue
		var text := "%s%s  Lv %d" % ["[E] " if item == equipped else "", item.display_name, level]
		var button := _button(list, text, _select.bind(item))
		button.icon = item.icon
		var color := RARITIES.colors[item.rarity]
		for color_name: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
			button.add_theme_color_override(color_name, color)
	if list.get_child_count() == 0:
		MenuUi.label(list, "No items yet.\nWin stages to find gear.")


func _build_details(parent: Node) -> void:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(box)
	if not _selected:
		MenuUi.label(box, "Select an item.")
		return
	var equipped := MetaProgression.equipped_item(_slot)
	var title := MenuUi.label(box, "%s (%s)" % [_selected.display_name,
			Upgrade.Rarity.keys()[_selected.rarity].capitalize()])
	title.add_theme_color_override(&"font_color", RARITIES.colors[_selected.rarity])
	var about := MenuUi.label(box, _selected.description)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_build_comparison(box, equipped)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(actions)
	if _selected == equipped:
		_button(actions, "Unequip", func() -> void:
			MetaProgression.unequip(_slot)
			_refresh())
	else:
		_button(actions, "Equip", func() -> void:
			MetaProgression.equip(_selected)
			_refresh())
	if SaveGame.item_level(_selected.id) >= MetaProgression.TABLE.max_level:
		MenuUi.label(actions, "Max level")
	else:
		var cost := MetaProgression.upgrade_cost(_selected)
		var button := _button(actions, "Upgrade %dg %dm" % [cost.x, cost.y], func() -> void:
			MetaProgression.upgrade(_selected)
			_refresh())
		button.disabled = not MetaProgression.can_upgrade(_selected)


# Current gear in this slot -> the selected item.
func _build_comparison(parent: Node, equipped: EquipmentData) -> void:
	var new_stats := MetaProgression.item_stats(_selected)
	var old_stats := MetaProgression.item_stats(equipped) if equipped else {}
	var keys := new_stats.keys()
	for stat: int in old_stats:
		if not stat in keys:
			keys.append(stat)
	for stat: int in keys:
		var before: float = old_stats.get(stat, 0.0)
		var after: float = new_stats.get(stat, 0.0)
		var text := "%s: %s" % [STAT_NAMES[stat], _format(stat, after)]
		if equipped != _selected:
			text = "%s: %s -> %s" % [STAT_NAMES[stat], _format(stat, before), _format(stat, after)]
		var line := MenuUi.label(parent, text)
		if equipped != _selected and not is_equal_approx(before, after):
			line.add_theme_color_override(&"font_color",
					Color(0.5, 1.0, 0.5) if after > before else Color(1.0, 0.5, 0.5))


func _format(stat: int, amount: float) -> String:
	if stat in FLAT_STATS:
		return str(snappedf(amount, 0.1)).trim_suffix(".0")
	return "%d%%" % roundi(amount * 100.0)


func _button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(80, 36)
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _show_slot(slot: int) -> void:
	_slot = slot as EquipmentData.Slot
	_selected = MetaProgression.equipped_item(_slot)
	_refresh()


func _select(item: EquipmentData) -> void:
	_selected = item
	_refresh()


# Deferred: the button that asked is part of what gets rebuilt.
func _refresh() -> void:
	_rebuild.call_deferred()
