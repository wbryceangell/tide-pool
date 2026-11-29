class_name Pellet
extends Node2D
## One food pellet. Keeps the Food contract: stage, try_eat, group Food.GROUP.

## Radius in pixels once landed.
const LANDED_RADIUS: float = 5.0
## How many times larger it is drawn at the surface.
const SURFACE_SCALE: float = 2.2

var stage: int = Food.SINKING
var rules: PoolRules = PoolRules.new()
var age: float = 0.0
var _gone: bool = false


func setup(pool_rules: PoolRules, at: Vector2) -> void:
	rules = pool_rules
	position = at
	stage = Food.SINKING
	age = 0.0


func _ready() -> void:
	add_to_group(Food.GROUP)


func _process(delta: float) -> void:
	if _gone:
		return
	age += delta
	if stage == Food.SINKING:
		if age >= rules.sink_seconds:
			stage = Food.LANDED
			age = 0.0
	elif age >= rules.rot_seconds:
		_leave()
	queue_redraw()


## True for the first caller only; the pellet then reports the meal and leaves.
func try_eat(species: StringName) -> bool:
	if _gone:
		return false
	Events.food_eaten.emit(global_position, species)
	_leave()
	return true


## 0.0 at the surface up to 1.0 when landed.
func sink_progress() -> float:
	if stage == Food.LANDED:
		return 1.0
	return clampf(age / rules.sink_seconds, 0.0, 1.0)


func _leave() -> void:
	_gone = true
	remove_from_group(Food.GROUP)
	queue_free()


func _draw() -> void:
	var t: float = sink_progress()
	var s: float = lerpf(SURFACE_SCALE, 1.0, t)
	var c: Color = rules.pellet
	c.a = lerpf(1.0, 0.75, t)
	if stage == Food.SINKING:
		draw_circle(Vector2.ZERO, LANDED_RADIUS * s * 1.4, Color(c, 0.25))
	draw_circle(Vector2.ZERO, LANDED_RADIUS * s, c)
	draw_arc(Vector2.ZERO, LANDED_RADIUS * s, 0.0, TAU, 16, Color(0, 0, 0, 0.3), 1.0)
