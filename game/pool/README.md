# game/pool/

Written by the Pool maker.

## Reference

- `pool.tscn` (`Scenes.POOL`, the main scene): Node2D with `pool.gd` (`class_name Pool`). Draws deep and shallow water, rock walls and two floor rocks; builds four wall `StaticBody2D`s on `Layers.WALLS` and two circle rocks on `Layers.ROCKS`; loads `Scenes.RULES` and every `.tres` in `Scenes.CREATURE_DIR`; adds `Scenes.HUD`; starts a run on ready.
- `start_run()`: clears creatures and pellets, emits `run_started`, `food_ready_changed`, `tide_changed(0)`, spawns each species' `start_count` on the `spawn_spread` circle round `spawn_center`, emits `species_count_changed` per species.
- `drop_food(at: Vector2) -> bool`, `is_open_water(at) -> bool`, `tide_fraction() -> float`, `creature_nodes() -> Array[Node]`; fields `rules`, `species_list`, `counts`, `elapsed`, `running`, `ready_pellets`.
- Input: `drop_food` click drops (or restarts when the run is over), `restart` restarts, `quit` quits.
- Events emitted: `run_started`, `food_dropped`, `food_ready_changed`, `food_eaten` (by pellets), `species_count_changed`, `tide_changed`, `run_ended`. Read: `creature_starved`.
- `pellet.gd` (`class_name Pellet`): Node2D in `Food.GROUP` with `stage`, `try_eat(species)`, `sink_progress()`; sinks `sink_seconds`, lands, rots after `rot_seconds`.
- Named consts: `Pool.WALL`, `SHALLOW_BAND`, `ROCK_RADIUS`, `ROCK_POSITIONS`, `WASH_ALPHA`; `Pellet.LANDED_RADIUS`, `SURFACE_SCALE`.
