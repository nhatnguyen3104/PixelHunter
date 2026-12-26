class_name AimSettings
extends Resource
## Player-configurable aiming. A Settings screen will edit and save this later.

enum Preference { HYBRID, AUTO_ONLY, MANUAL_ONLY }

@export var preference := Preference.HYBRID
