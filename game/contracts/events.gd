extends Node
## The Events autoload: every signal that crosses a folder. Emit and connect here; never reach into
## another folder's nodes. Species are the `species` ids from CreatureData. Creature ids are
## get_instance_id() of the creature node.

## The pool started a new run.
signal run_started
## The player dropped a pellet at this point in the pool.
signal food_dropped(at: Vector2)
## Pellets ready to drop changed (0 to max).
signal food_ready_changed(ready: int, max_ready: int)
## A creature ate a pellet at this point.
signal food_eaten(at: Vector2, species: StringName)
## A creature's hunger changed; fraction is 1.0 when full and 0.0 when starving.
signal hunger_changed(creature_id: int, species: StringName, fraction: float)
## A creature reached empty hunger and is about to leave the pool.
signal creature_starved(creature_id: int, species: StringName)
## The number of living members of a species changed.
signal species_count_changed(species: StringName, count: int)
## The tide bar moved; fraction runs from 0.0 at the run's start to 1.0 when the sea returns.
signal tide_changed(fraction: float)
## The run is over. survivors maps each species id to its living count.
signal run_ended(won: bool, survivors: Dictionary)
