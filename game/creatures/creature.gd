class_name Creature
extends CharacterBody2D
## One pool creature: seeks the nearest pellet it can eat, eats it, grows hungry, starves.
## Behaviour comes only from its CreatureData and the PoolRules; call setup() before add_child.

## Wander speed as a share of the species speed.
const WANDER_SPEED_FRACTION: float = 0.3
## Seconds between a wanderer picking a new point.
const WANDER_INTERVAL: float = 2.5
## How far from itself a wanderer picks its next point, in pixels.
const WANDER_DISTANCE: float = 120.0
## Seconds the starved creature takes to fade out.
const FADE_SECONDS: float = 1.0
## Smallest hunger change that is announced.
const HUNGER_EMIT_STEP: float = 0.01

var data: CreatureData
var rules: PoolRules
## 1.0 full, 0.0 starving.
var hunger: float = 1.0
var facing: Vector2 = Vector2.RIGHT

var _last_emitted: float = 1.0
var _wander_target: Vector2 = Vector2.ZERO
var _wander_left: float = 0.0
var _starved: bool = false
var _fade_left: float = 0.0


func setup(creature_data: CreatureData, pool_rules: PoolRules) -> void:
	data = creature_data
	rules = pool_rules
	hunger = 1.0
	_last_emitted = 1.0
	collision_layer = Layers.CREATURES
	collision_mask = Layers.WALLS
	if data.blocked_by_rocks:
		collision_mask |= Layers.ROCKS
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _ready() -> void:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = data.body_radius
	shape.shape = circle
	add_child(shape)
	Events.hunger_changed.emit(get_instance_id(), data.species, hunger)


func _physics_process(delta: float) -> void:
	if _starved:
		_fade(delta)
		return
	_drain(delta)
	if _starved:
		return
	var pellet: Node2D = _nearest_pellet()
	var dir: Vector2 = Vector2.ZERO
	var speed: float = data.speed
	if pellet != null:
		dir = global_position.direction_to(pellet.global_position)
		_try_eat(pellet)
	else:
		speed *= WANDER_SPEED_FRACTION
		dir = _wander_dir(delta)
	velocity = dir * speed
	if velocity.length() > 0.01:
		facing = velocity.normalized()
	move_and_slide()
	queue_redraw()


func _drain(delta: float) -> void:
	hunger = maxf(0.0, hunger - delta / data.hunger_seconds)
	if hunger <= 0.0:
		_emit_hunger()
		_starved = true
		_fade_left = FADE_SECONDS
		velocity = Vector2.ZERO
		Events.creature_starved.emit(get_instance_id(), data.species)
	elif _last_emitted - hunger >= HUNGER_EMIT_STEP:
		_emit_hunger()


func _emit_hunger() -> void:
	_last_emitted = hunger
	Events.hunger_changed.emit(get_instance_id(), data.species, hunger)


func _fade(delta: float) -> void:
	_fade_left -= delta
	modulate.a = clampf(_fade_left / FADE_SECONDS, 0.0, 1.0)
	if _fade_left <= 0.0:
		queue_free()


func _nearest_pellet() -> Node2D:
	var wanted: int = Food.SINKING if data.feeds == CreatureData.Feeds.WATER else Food.LANDED
	var best: Node2D = null
	var best_dist: float = data.sense_radius
	for node: Node in get_tree().get_nodes_in_group(Food.GROUP):
		var p := node as Node2D
		if p == null or p.get("stage") != wanted:
			continue
		var d: float = global_position.distance_to(p.global_position)
		if d <= best_dist:
			best_dist = d
			best = p
	return best


func _try_eat(pellet: Node2D) -> void:
	var edge: float = global_position.distance_to(pellet.global_position) - data.body_radius
	if edge > rules.eat_reach:
		return
	if pellet.try_eat(data.species):
		hunger = minf(1.0, hunger + rules.meal_fraction)
		_emit_hunger()


func _wander_dir(delta: float) -> Vector2:
	_wander_left -= delta
	if _wander_left <= 0.0 or global_position.distance_to(_wander_target) < 5.0:
		_wander_left = WANDER_INTERVAL
		_wander_target = global_position + Vector2.from_angle(randf() * TAU) * WANDER_DISTANCE * randf_range(0.5, 1.0)
	return global_position.direction_to(_wander_target)


func _draw() -> void:
	if data != null:
		BodyArt.draw(self, data.body, Vector2.ZERO, data.body_radius, data.color, facing)
