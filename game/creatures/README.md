# game/creatures/

Written by the Creatures maker.

## Reference

- Scene: `Scenes.CREATURE` = `res://game/creatures/creature.tscn`, a `CharacterBody2D` with script `creature.gd` (`class_name Creature`).
- `setup(data: CreatureData, rules: PoolRules) -> void`: call before `add_child`. Sets collision layer `Layers.CREATURES`, mask `Layers.WALLS` (plus `Layers.ROCKS` if `blocked_by_rocks`).
- Behaviour: seeks the nearest `Food.GROUP` pellet within `sense_radius` whose `stage` matches `feeds`; wanders otherwise; calls `try_eat` when its edge is within `rules.eat_reach`; meals refill `rules.meal_fraction`.
- Signals emitted: `Events.hunger_changed` (on ready, every 0.01 of change, every meal), `Events.creature_starved` (once, then fades and frees).
- Named consts in `creature.gd`: `WANDER_SPEED_FRACTION`, `WANDER_INTERVAL`, `WANDER_DISTANCE`, `FADE_SECONDS`.
- `preview.tscn`: one of each body over deep water, for screenshots.
