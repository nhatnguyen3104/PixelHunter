class_name SpawnConfig
extends Resource
## Who spawns, how often, and how the run gets harder.

@export var roster: Array[EnemyData] = []
## Multiplies every enemy's unlock time. Below 1 brings them in sooner.
@export_range(0.0, 3.0) var unlock_scale := 1.0

@export_group("Waves")
@export_range(0.1, 30.0) var start_interval := 2.2
@export_range(0.1, 30.0) var end_interval := 0.9
@export_range(1.0, 3600.0) var ramp_seconds := 150.0
@export_range(1, 100) var max_alive := 25
@export_range(0.0, 30.0) var max_alive_per_minute := 0.0
## Warning shown before an enemy appears.
@export_range(0.0, 3.0) var warning_time := 0.7
@export_range(0.0, 600.0) var min_distance := 180.0

@export_group("Squads")
@export var squads: Array[SquadData] = []
@export_range(1.0, 600.0) var squad_interval := 25.0

@export_group("Scaling per minute")
@export_range(0.0, 3.0) var health_per_minute := 0.15
@export_range(0.0, 3.0) var damage_per_minute := 0.0
@export_range(0.0, 1.0) var speed_per_minute := 0.0
@export_range(1.0, 3.0) var max_speed_scale := 1.35

@export_group("Elite")
@export var elite: EliteData
@export var elite_enemy: EnemyData
@export_range(1.0, 3600.0) var elite_interval := 50.0
@export_range(0.0, 60.0) var elite_interval_drop := 0.0
@export_range(1.0, 600.0) var elite_min_interval := 20.0

@export_group("Boss")
@export var boss: EnemyData
@export_range(0.0, 3600.0) var boss_time := 150.0
## Seconds after a boss dies until the next. 0 means only one.
@export_range(0.0, 3600.0) var boss_repeat := 0.0
## Extra health for each boss after the first.
@export_range(0.0, 5.0) var boss_health_growth := 0.5
@export var boss_pauses_waves := true
