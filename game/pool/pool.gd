class_name Pool
extends Node2D
## The pool: draws the water and rocks, spawns the creatures, drops pellets, runs the tide and the run's end.

const SIZE: Vector2 = Vector2(1280, 720)
const WALL: float = 40.0
## Width of the shallow band along the inside of the walls.
const SHALLOW_BAND: float = 70.0
const ROCK_RADIUS: float = 56.0
const ROCK_POSITIONS: Array[Vector2] = [Vector2(480, 260), Vector2(820, 440)]
## Opacity of the incoming tide's wash.
const WASH_ALPHA: float = 0.45

var rules: PoolRules = PoolRules.new()
var species_list: Array[CreatureData] = []
var counts: Dictionary = {}
var elapsed: float = 0.0
var running: bool = false
var ready_pellets: int = 0

var _refill: float = 0.0
var _creatures: Node2D
var _pellets: Node2D
var _wash: Node2D
var _hud: Node


func _ready() -> void:
	_load_data()
	_build_bodies()
	_creatures = Node2D.new()
	_pellets = Node2D.new()
	_wash = Node2D.new()
	_wash.z_index = 10
	_wash.draw.connect(_draw_wash)
	add_child(_creatures)
	add_child(_pellets)
	add_child(_wash)
	var hud_scene: PackedScene = load(Scenes.HUD)
	_hud = hud_scene.instantiate()
	add_child(_hud)
	Events.creature_starved.connect(_on_creature_starved)
	start_run()


func _load_data() -> void:
	var r: Resource = load(Scenes.RULES)
	if r is PoolRules:
		rules = r
	species_list.clear()
	var names: Array[String] = []
	for f: String in DirAccess.get_files_at(Scenes.CREATURE_DIR):
		names.append(f.trim_suffix(".remap"))
	names.sort()
	for f: String in names:
		if f.ends_with(".tres"):
			var d: Resource = load(Scenes.CREATURE_DIR + f)
			if d is CreatureData:
				species_list.append(d)


func _build_bodies() -> void:
	var walls: Array[Rect2] = [
		Rect2(0, 0, SIZE.x, WALL), Rect2(0, SIZE.y - WALL, SIZE.x, WALL),
		Rect2(0, 0, WALL, SIZE.y), Rect2(SIZE.x - WALL, 0, WALL, SIZE.y)]
	for r: Rect2 in walls:
		var body := StaticBody2D.new()
		body.collision_layer = Layers.WALLS
		body.collision_mask = 0
		body.position = r.get_center()
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		shape.shape = rect
		body.add_child(shape)
		add_child(body)
	for p: Vector2 in ROCK_POSITIONS:
		var body := StaticBody2D.new()
		body.collision_layer = Layers.ROCKS
		body.collision_mask = 0
		body.position = p
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = ROCK_RADIUS
		shape.shape = circle
		body.add_child(shape)
		add_child(body)


## Starts a fresh run: clears creatures and pellets, spawns every species.
func start_run() -> void:
	for n: Node in _creatures.get_children():
		_creatures.remove_child(n)
		n.queue_free()
	for n: Node in _pellets.get_children():
		_pellets.remove_child(n)
		n.queue_free()
	_creatures.process_mode = Node.PROCESS_MODE_INHERIT
	_pellets.process_mode = Node.PROCESS_MODE_INHERIT
	elapsed = 0.0
	_refill = 0.0
	ready_pellets = rules.pellet_max
	running = true
	counts.clear()
	_wash.queue_redraw()
	Events.run_started.emit()
	Events.food_ready_changed.emit(ready_pellets, rules.pellet_max)
	Events.tide_changed.emit(0.0)
	var scene: PackedScene = load(Scenes.CREATURE)
	for d: CreatureData in species_list:
		counts[d.species] = d.start_count
		for i: int in d.start_count:
			var angle: float = TAU * float(i) / float(d.start_count)
			var c: Node2D = scene.instantiate()
			c.setup(d, rules)
			c.position = d.spawn_center + Vector2.from_angle(angle) * d.spawn_spread
			_creatures.add_child(c)
		Events.species_count_changed.emit(d.species, d.start_count)


func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if ready_pellets < rules.pellet_max:
		_refill += delta
		while _refill >= rules.pellet_refill_seconds and ready_pellets < rules.pellet_max:
			_refill -= rules.pellet_refill_seconds
			ready_pellets += 1
			Events.food_ready_changed.emit(ready_pellets, rules.pellet_max)
	else:
		_refill = 0.0
	var tide: float = tide_fraction()
	Events.tide_changed.emit(tide)
	_wash.queue_redraw()
	if tide >= 1.0:
		_end(true)


func tide_fraction() -> float:
	return clampf(elapsed / rules.run_seconds, 0.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"quit"):
		get_tree().quit()
	elif event.is_action_pressed(&"restart"):
		start_run()
	elif event.is_action_pressed(&"drop_food"):
		if running:
			drop_food(get_global_mouse_position())
		else:
			start_run()


## True when a pellet could land at this point: inside the walls and off every rock.
func is_open_water(at: Vector2) -> bool:
	if not Rect2(WALL, WALL, SIZE.x - WALL * 2.0, SIZE.y - WALL * 2.0).has_point(at):
		return false
	for p: Vector2 in ROCK_POSITIONS:
		if at.distance_to(p) <= ROCK_RADIUS:
			return false
	return true


## Drops a pellet at a point in open water if one is ready. Returns whether it did.
func drop_food(at: Vector2) -> bool:
	if not running or ready_pellets <= 0 or not is_open_water(at):
		return false
	ready_pellets -= 1
	var p := Pellet.new()
	p.setup(rules, at)
	_pellets.add_child(p)
	Events.food_dropped.emit(at)
	Events.food_ready_changed.emit(ready_pellets, rules.pellet_max)
	return true


func _on_creature_starved(_id: int, species: StringName) -> void:
	if not running or not counts.has(species):
		return
	counts[species] = maxi(0, int(counts[species]) - 1)
	Events.species_count_changed.emit(species, counts[species])
	if counts[species] == 0:
		_end(false)


func _end(won: bool) -> void:
	if not running:
		return
	running = false
	_creatures.process_mode = Node.PROCESS_MODE_DISABLED
	_pellets.process_mode = Node.PROCESS_MODE_DISABLED
	Events.run_ended.emit(won, counts.duplicate())


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), rules.rock)
	var inner := Rect2(WALL, WALL, SIZE.x - WALL * 2.0, SIZE.y - WALL * 2.0)
	draw_rect(inner, rules.shallow_water)
	draw_rect(inner.grow(-SHALLOW_BAND), rules.deep_water)
	for p: Vector2 in ROCK_POSITIONS:
		draw_circle(p + Vector2(4, 6), ROCK_RADIUS, Color(0, 0, 0, 0.25))
		draw_circle(p, ROCK_RADIUS, rules.rock)
		draw_circle(p + Vector2(-10, -12), ROCK_RADIUS * 0.6, rules.rock.lightened(0.12))
		draw_arc(p, ROCK_RADIUS, 0.0, TAU, 32, rules.rock.darkened(0.3), 3.0)


func _draw_wash() -> void:
	var span: float = rules.wash_in_seconds
	if span <= 0.0:
		return
	var t: float = clampf((elapsed - (rules.run_seconds - span)) / span, 0.0, 1.0)
	if t <= 0.0:
		return
	var w: float = (SIZE.x - WALL * 2.0) * t
	var c: Color = rules.shallow_water
	c.a = WASH_ALPHA
	var x: float = SIZE.x - WALL - w
	_wash.draw_rect(Rect2(x, WALL, w, SIZE.y - WALL * 2.0), c)
	_wash.draw_rect(Rect2(x, WALL, 4.0, SIZE.y - WALL * 2.0), Color(1, 1, 1, 0.5))


## Every creature now in the pool.
func creature_nodes() -> Array[Node]:
	return _creatures.get_children()
