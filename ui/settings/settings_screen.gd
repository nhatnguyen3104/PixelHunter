class_name SettingsScreen
extends Control

signal back_pressed

var _aim: AimSettings = preload("res://data/aim_settings.tres")
const AIM_NAMES: Array[String] = ["Hybrid", "Auto only", "Manual only"]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := MenuUi.column(self, "SETTINGS")
	for bus: String in ["Music", "SFX"]:
		MenuUi.label(box, bus + " volume")
		var slider := HSlider.new()
		slider.custom_minimum_size = Vector2(220, 32)
		slider.max_value = 1.0
		slider.step = 0.1
		slider.value = SaveGame.volume(bus)
		slider.value_changed.connect(func(value: float) -> void:
			Sound.set_volume(bus, value)
			SaveGame.set_volume(bus, value))
		box.add_child(slider)
	var aim := MenuUi.button(box, "Aim: " + AIM_NAMES[_aim.preference], func() -> void: pass)
	aim.pressed.connect(func() -> void:
		_aim.preference = ((_aim.preference + 1) % 3) as AimSettings.Preference
		SaveGame.set_aim_preference(_aim.preference)
		aim.text = "Aim: " + AIM_NAMES[_aim.preference])
	var replay := MenuUi.button(box, "Replay tutorial", func() -> void: SaveGame.set_tutorial_done(false))
	replay.pressed.connect(func() -> void: replay.text = "Tutorial on next run")
	MenuUi.button(box, "Back", back_pressed.emit).grab_focus()
