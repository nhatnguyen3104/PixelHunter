#!/usr/bin/env python3
"""Run from the project root after Prompt 06. Changes nothing if any edit fails."""
import pathlib, sys

EDITS = {
 "core/save/save_game.gd": [(
  'static func set_tutorial_done() -> void:\n\t_data().set_value("player", "tutorial_done", true)\n\tcommit()\n',
  'static func set_tutorial_done(done := true) -> void:\n\t_data().set_value("player", "tutorial_done", done)\n\tcommit()\n\n\n'
  'static func volume(bus: String) -> float:\n\treturn clampf(_float("settings", bus, 0.8), 0.0, 1.0)\n\n\n'
  'static func set_volume(bus: String, value: float) -> void:\n\t_data().set_value("settings", bus, value)\n\tcommit()\n')],
 "core/main.gd": [
  ("func _ready() -> void:\n", "func _ready() -> void:\n\tUiStyle.apply()\n\tadd_child(Sound.new())\n"),
  ("or _screen is EquipmentScreen:", "or _screen is EquipmentScreen or _screen is SettingsScreen:"),
  ("\t_change_screen(home)\n",
   "\thome.settings_pressed.connect(_show_settings, CONNECT_DEFERRED)\n\t_change_screen(home)\n"),
  ("func _select_weapon(", "func _show_settings() -> void:\n\tvar screen := SettingsScreen.new()\n"
   "\tscreen.back_pressed.connect(_show_home, CONNECT_DEFERRED)\n\t_change_screen(screen)\n\n\nfunc _select_weapon("),
 ],
 "ui/home/home_screen.gd": [
  ("signal equipment_pressed\n", "signal equipment_pressed\nsignal settings_pressed\n"),
  ('\tMenuUi.button(box, "Equipment", equipment_pressed.emit)\n',
   '\tMenuUi.button(box, "Equipment", equipment_pressed.emit)\n\tMenuUi.button(box, "Settings", settings_pressed.emit)\n'),
 ],
 "ui/result/result_screen.gd": [(
  '\tif summary.victory:\n\t\ttitle = "VICTORY"\n',
  '\tif summary.victory:\n\t\ttitle = "VICTORY"\n\telif not summary.endless:\n\t\ttitle = "DEFEAT"\n')],
 "gameplay/gameplay.gd": [(
  "\t_spawn_treasures()\n",
  "\tUiStyle.inset(_hud)\n"
  "\tSound.hook_run(_player, _experience, _spawner, _arena, $LevelUpScreen)\n"
  "\tif not SaveGame.is_tutorial_done():\n\t\tvar tutorial := Tutorial.new()\n\t\tadd_child(tutorial)\n"
  "\t\ttutorial.setup(_player, _input, _experience, _spawner, $LevelUpScreen, _hud)\n"
  "\t_spawn_treasures()\n")],
}

results = {}
for name, edits in EDITS.items():
    path = pathlib.Path(name)
    if not path.is_file():
        sys.exit(f"Missing {name}. Run this from the project root.")
    text = path.read_bytes().decode("utf-8").replace("\r\n", "\n")
    for old, new in edits:
        if new in text or text.count(old) != 1:
            sys.exit(f"{name}: cannot apply {old!r}. Nothing was changed.")
        text = text.replace(old, new)
    results[path] = text
for path, text in results.items():
    path.write_bytes(text.encode("utf-8"))
    print("edited", path)
