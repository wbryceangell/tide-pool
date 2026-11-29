class_name CreatureData
extends Resource
## One species. Content writes one .tres of this shape per species in game/data/creatures/.

enum Feeds { WATER, FLOOR }

## Id used in every signal, such as &"goby".
@export var species: StringName = &""
## The name the HUD and results screen show.
@export var display_name: String = ""
## Members alive at the start of a run.
@export_range(1, 12, 1) var start_count: int = 1
## Movement speed in pixels per second.
@export_range(5.0, 400.0, 1.0) var speed: float = 100.0
## WATER eats sinking pellets only; FLOOR eats landed pellets only.
@export var feeds: Feeds = Feeds.FLOOR
## Seconds for a full hunger meter to drain to empty.
@export_range(5.0, 120.0, 0.5) var hunger_seconds: float = 30.0
## How far away, in pixels, it notices a pellet it can eat.
@export_range(20.0, 800.0, 5.0) var sense_radius: float = 200.0
## True when it collides with the floor rocks (Layers.ROCKS); false when it swims over them.
@export var blocked_by_rocks: bool = true
## Body radius in pixels, used for drawing and for its collision circle.
@export_range(4.0, 60.0, 1.0) var body_radius: float = 14.0
## Which outline BodyArt draws for it.
@export var body: BodyArt.Body = BodyArt.Body.FISH
## Body colour.
@export var color: Color = Color.WHITE
## Centre of the area its members spawn in, in pool pixels (1280 x 720).
@export var spawn_center: Vector2 = Vector2(640, 360)
## Members spawn spread evenly on a circle of this radius around spawn_center.
@export_range(0.0, 300.0, 1.0) var spawn_spread: float = 60.0
