#!/usr/bin/env python3
"""Run from the project root: python apply_edits.py
Makes small edits to four existing scripts. Changes nothing if any edit fails."""
import pathlib, sys

EDITS = {
 "upgrades/run_stats.gd": [(
  "func total(stat: Upgrade.Stat) -> float:\n\treturn _totals.get(stat, 0.0)\n",
  "func total(stat: Upgrade.Stat) -> float:\n\treturn _totals.get(stat, 0.0)\n\n\n"
  "## A new RunStats holding both sets of bonuses. Neither original changes.\n"
  "func plus(other: RunStats) -> RunStats:\n\tvar sum := RunStats.new()\n"
  "\tsum._totals = _totals.duplicate()\n\tfor stat: int in other._totals:\n"
  "\t\tsum.add(stat as Upgrade.Stat, other._totals[stat])\n\treturn sum\n")],
 "gameplay/run_summary.gd": [(
  "var coins := 0\n",
  "var coins := 0\nvar materials := 0\n## Messages about new items and unlocks.\nvar unlocks := PackedStringArray()\n")],
 "player/player.gd": [
  ("var run_stats := RunStats.new()\n",
   "var run_stats := RunStats.new()\n## Bonuses from equipment. Kept apart from the run's upgrades.\n"
   "var gear_stats := RunStats.new()\n\n# Gear plus upgrades, rebuilt by refresh_stats().\nvar _stats := RunStats.new()\n"),
  ("\tweapon.apply_stats(run_stats)\n\tweapon.attacked", "\tweapon.apply_stats(_stats)\n\tweapon.attacked"),
  ("## Recalculates everything upgrades can change.\nfunc refresh_stats() -> void:\n",
   "## Replaces the equipment bonuses. Safe to call again.\nfunc set_gear(stats: RunStats) -> void:\n"
   "\tgear_stats = stats\n\trefresh_stats()\n\n\n"
   "## Recalculates everything upgrades and gear can change.\nfunc refresh_stats() -> void:\n\t_stats = gear_stats.plus(run_stats)\n"),
  ("run_stats.total(Upgrade.Stat.MOVE_SPEED)", "_stats.total(Upgrade.Stat.MOVE_SPEED)"),
  ("run_stats.total(Upgrade.Stat.MAX_HP)", "_stats.total(Upgrade.Stat.MAX_HP)"),
  ("run_stats.total(Upgrade.Stat.DEFENSE)", "_stats.total(Upgrade.Stat.DEFENSE)"),
  ("run_stats.total(Upgrade.Stat.DAMAGE_REDUCTION)", "_stats.total(Upgrade.Stat.DAMAGE_REDUCTION)"),
  ("run_stats.total(Upgrade.Stat.DODGE)", "_stats.total(Upgrade.Stat.DODGE)"),
  ("\t\tweapon.apply_stats(run_stats)\n", "\t\tweapon.apply_stats(_stats)\n"),
  ("run_stats.total(Upgrade.Stat.REGEN)", "_stats.total(Upgrade.Stat.REGEN)"),
 ],
 "gameplay/gameplay.gd": [
  ("\t_setup_camera()\n\tget_viewport()",
   "\t_player.set_gear(MetaProgression.loadout_stats())\n\t_setup_camera()\n\tget_viewport()"),
  ("\t\t_pause_game()\n\n\nfunc _physics_process",
   "\t\t# A won stage is saved at once, in case Android kills the app.\n"
   "\t\tif _completing:\n\t\t\tfinish_run()\n\t\telse:\n\t\t\t_pause_game()\n\n\nfunc _physics_process"),
  ("\tSaveGame.record(config, _summary)\n",
   "\tMetaProgression.grant(config, _summary)\n\tSaveGame.record(config, _summary)\n"),
 ],
}

results = {}
for name, edits in EDITS.items():
    path = pathlib.Path(name)
    if not path.is_file():
        sys.exit(f"Missing {name}. Run this from the project root.")
    text = path.read_bytes().decode("utf-8").replace("\r\n", "\n")
    for old, new in edits:
        if text.count(old) != 1:
            sys.exit(f"{name}: expected one match for {old!r}. Nothing was changed.")
        text = text.replace(old, new)
    results[path] = text
for path, text in results.items():
    path.write_bytes(text.encode("utf-8"))
    print("edited", path)
