# Pixel Hunter

Top-down 2D pixel-art action roguelite for Android. Godot 4.8, GDScript only.

## Run
1. Open Godot 4.8, choose **Import**, and select `project.godot`.
2. Press **F5**. The Home screen opens.

## Folders
| Folder | Contents |
|---|---|
| `core/` | Entry point, scene flow, shared game-wide code |
| `gameplay/` | Run loop and rules that tie features together |
| `player/` | Player scene and scripts |
| `weapons/` | Weapons and projectiles |
| `enemies/` | Enemy scenes and behavior |
| `combat/` | Damage, health, hit detection |
| `upgrades/` | In-run upgrades |
| `equipment/` | Persistent gear |
| `maps/` | Levels, rooms, tilemap scenes |
| `ui/` | HUD, menus, touch controls |
| `data/` | Game definitions and balance values (`.tres` instances) |
| `audio/` | Music and sound effects |
| `art/` | Sprites, tilesets, fonts |
| `resources/` | Shared engine resources: themes, materials, TileSets |

## Conventions
- Keep a scene and its script together in the feature folder.
- Name files and folders in `snake_case` (Android paths are case-sensitive).
- A custom `Resource` script lives with its feature; its `.tres` instances go in `data/`.
- Empty folders hold a `.gitkeep`; delete it once the folder has files.

## Display
640x360 base resolution, integer scaling, landscape (either way up).
Wider screens show more of the world, so anchor UI to the edges.

See `art/RENDERING.md` for asset and scene rules. Run `core/debug/pixel_check.tscn` (F6) to check rendering.

## Game flow
Home → Gameplay → Result → Home, owned by `core/main.gd`. Screens emit signals and never load each other.

## Controls
| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Move (`move_*`) | WASD, arrows | Left stick |
| `attack` | Left click, J | X |
| `skill` | Right click, K, Space | Y |
| `pause` | Esc, P, Android back | Start |

UI navigation uses Godot's built-in `ui_*` actions. Gameplay reads `core/input/player_input.gd`, never devices directly.

Movement by touch: `ui/controls/virtual_joystick.tscn` (Godot's `VirtualJoystick`) presses the `move_*` actions; set the `action_*` properties on each instance. Its deadzone is 0 so the input map's 0.2 is the only one.

## Android
1. **Editor > Manage Export Templates**: install the 4.8 templates.
2. **Project > Setup Android Build...**: installs the Android and Java SDKs.
3. On the phone, enable Developer options and USB debugging, then connect it.
4. Use the one-click deploy button at the top right of the editor, or **Project > Export > Android > Export Project**.

Before publishing:
- Replace the `com.example.pixelhunter` package name. It is permanent once published.
- Play needs an AAB: enable **Use Gradle Build** and install the Android build template.
- Create a release keystore, back it up, and never commit it.
- Replace the placeholder icon (`art/icon.png`).

The game is offline: the preset requests no permissions. Keep `INTERNET` off.

## Player
`player/player.tscn` is reusable: set `move_direction` (and `aim_direction` when combat aims), call `attack()`, damage through `health`, and listen for `died`. It reads no input.

Physics layers: 1 world, 2 player, 3 enemy, 4 player_hurtbox, 5 enemy_hurtbox. Enemy attacks mask layer 4.

Placeholder art: `art/player/player_placeholder.png`, 24x24 frames. To replace it, edit `player/player_frames.tres` in the SpriteFrames panel and keep the names `idle`, `move`, `attack`, `hurt`, `death`. `attack`, `hurt` and `death` must not loop.

## Aiming
`Player.aim` (`combat/aim/`) is what weapons read: `direction`, `target`, `mode`, `is_engaged()`. Set `attack_range` from the weapon. Only fire at a target when `target` is not null.

Targets are physics bodies on layer 3 (enemy), optionally with a `Health` child. Preference (hybrid, auto only, manual only) is in `data/aim_settings.tres`.

## Weapons
| Part | Role |
|---|---|
| `weapons/weapon_data.gd` (`WeaponData`) | Definition: name, art, damage, speed, range, projectile speed, behavior, skill, upgrade pool |
| `weapons/weapon.gd` + `weapon.tscn` | Runtime: cooldowns and the current, upgradeable stats |
| `weapons/behaviors/` | What one attack does (`ProjectileBehavior` so far) |
| `weapons/skills/` | `ActiveSkill` base; no skills yet |

`data/weapons/bow.tres` is the Archer's bow. `starting_weapon` on the Gameplay node picks the weapon.

### New weapon
1. In `data/weapons/`: **New > Resource > WeaponData**.
2. Set name, texture, damage, attack speed and range.
3. **Behavior**: New ProjectileBehavior, assign a `projectile_scene`, and set **Projectile Speed** above 0. For your own arrow or bolt, make a scene inherited from `combat/projectile/projectile.tscn`.
4. Optionally create an `UpgradePool` and assign it.
5. Drag the file onto **Starting Weapon** in `gameplay/gameplay.tscn`.

A new way of attacking (such as a melee swing) is a script extending `AttackBehavior`. Behaviors and skills are shared, so keep runtime state out of them.

## Combat
- `combat/attack_stats.gd`: damage, multiplier, critical hits, knockback, element. Instances are in `data/`.
- `combat/hurtbox.gd`: receives hits, applies the target's multiplier and immunity time.
- `combat/projectile/projectile.tscn`: inherit it for new projectiles. Set `speed`, `lifetime`, `pierce`, `attack`, add to the tree, then `launch()`. Its mask decides targets (17 = world + enemies, 9 = world + player). Above about 600 px/s it may skip small targets.
- `combat/contact_damage.gd`, `combat/knockback.gd`, `combat/feedback/`.

Damage = damage x damage_multiplier x (crit_multiplier on a critical) x target's damage_taken_multiplier, rounded.

## XP and level-ups
Enemy (`xp_value`) drops a gem, the player's `PickupCollector` pulls it in, `Experience` counts it, and `LevelUpController` pauses, offers three choices and applies the pick.

Upgrades are data in `data/upgrades/`. To add one, create an `Upgrade` resource with a unique `id` and add it to `general_pool.tres`. Weapon-only upgrades go in that weapon's `upgrade_pool` (`bow_pool.tres` is empty). A new kind of effect means a new `Stat`, or a subclass overriding `apply()`.

## The run
`gameplay/gameplay.tscn` connects the arena (`maps/arena/`), player, `EnemySpawner` and level-up flow. Death ends the run and passes a `RunSummary` to the result screen. Difficulty is set on the `EnemySpawner` node; enemy speed, health and XP on `enemies/enemy.tscn`.
