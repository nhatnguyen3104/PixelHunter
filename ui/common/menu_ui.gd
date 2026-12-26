class_name MenuUi
extends RefCounted
## Builds the plain centred menus, so they share one look.


## Returns a column centred on the screen.
static func column(parent: Node, title: String) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	center.add_child(box)
	var heading := label(box, title)
	heading.add_theme_font_size_override(&"font_size", 24)
	return box


static func label(parent: Node, text: String) -> Label:
	var made := Label.new()
	made.text = text
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(made)
	return made


static func button(parent: Node, text: String, action: Callable) -> Button:
	var made := Button.new()
	made.text = text
	made.custom_minimum_size = Vector2(180, 40)
	made.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	made.pressed.connect(action)
	parent.add_child(made)
	return made
