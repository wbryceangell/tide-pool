class_name Scenes
extends RefCounted
## Paths where one folder's scenes and data are found by another. A folder owns the file at its path.

const POOL: String = "res://game/pool/pool.tscn"
## Root script has `func setup(data: CreatureData, rules: PoolRules) -> void`, called before add_child.
const CREATURE: String = "res://game/creatures/creature.tscn"
## A CanvasLayer that draws the HUD and, after Events.run_ended, the results overlay.
const HUD: String = "res://game/ui/hud.tscn"
## One CreatureData .tres per species; read every file in the folder.
const CREATURE_DIR: String = "res://game/data/creatures/"
const RULES: String = "res://game/data/pool_rules.tres"
