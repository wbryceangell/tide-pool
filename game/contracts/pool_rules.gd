class_name PoolRules
extends Resource
## The rules of one run. Content writes the one file at Scenes.RULES.

## Seconds from the run's start until the tide returns.
@export_range(10.0, 600.0, 1.0) var run_seconds: float = 90.0
## Seconds before the end when water starts washing in from the right edge.
@export_range(0.0, 60.0, 1.0) var wash_in_seconds: float = 10.0
## Pellets ready at once.
@export_range(1, 20, 1) var pellet_max: int = 5
## Seconds for one spent pellet to come back.
@export_range(0.1, 20.0, 0.1) var pellet_refill_seconds: float = 2.0
## Seconds for a pellet to sink from the surface to the floor.
@export_range(0.5, 20.0, 0.1) var sink_seconds: float = 3.0
## Seconds a landed pellet lasts before it rots away.
@export_range(1.0, 60.0, 0.5) var rot_seconds: float = 10.0
## Share of a full hunger meter one pellet refills.
@export_range(0.05, 1.0, 0.05) var meal_fraction: float = 0.6
## Hunger fraction below which the HUD flashes that species' icon.
@export_range(0.0, 1.0, 0.05) var low_hunger_fraction: float = 0.25
## Pixels from a pellet's centre at which a creature's edge counts as touching it.
@export_range(1.0, 40.0, 1.0) var eat_reach: float = 8.0
@export var deep_water: Color = Color("1d4e5f")
@export var shallow_water: Color = Color("3f8f9a")
@export var rock: Color = Color("5b5249")
@export var pellet: Color = Color("f4ecd6")
