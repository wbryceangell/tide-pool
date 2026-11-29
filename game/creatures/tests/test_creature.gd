extends GutTest

class StubPellet extends Node2D:
	var stage: int = Food.LANDED
	var eaten_by: Array[StringName] = []
	var taken: bool = false

	func try_eat(species: StringName) -> bool:
		if taken:
			return false
		taken = true
		eaten_by.append(species)
		return true


var rules: PoolRules


func before_each() -> void:
	rules = PoolRules.new()


func _make(feeds: CreatureData.Feeds = CreatureData.Feeds.FLOOR, rocks: bool = true) -> Creature:
	var d := CreatureData.new()
	d.species = &"test_species"
	d.feeds = feeds
	d.blocked_by_rocks = rocks
	d.speed = 100.0
	d.hunger_seconds = 10.0
	d.sense_radius = 300.0
	d.body_radius = 10.0
	var c: Creature = (load(Scenes.CREATURE) as PackedScene).instantiate()
	c.setup(d, rules)
	add_child_autofree(c)
	c.global_position = Vector2(100, 100)
	return c


func _pellet(at: Vector2, stage: int) -> StubPellet:
	var p := StubPellet.new()
	p.stage = stage
	p.add_to_group(Food.GROUP)
	add_child_autofree(p)
	p.global_position = at
	return p


func test_scene_root_is_character_body() -> void:
	var c: Creature = _make()
	assert_true(c is CharacterBody2D)
	assert_true(c.has_method("setup"))


func test_hunger_starts_full_and_drains() -> void:
	var c: Creature = _make()
	assert_eq(c.hunger, 1.0)
	var got: Array[float] = []
	var cb: Callable = func(id: int, _s: StringName, f: float) -> void:
		if id == c.get_instance_id():
			got.append(f)
	Events.hunger_changed.connect(cb)
	c._physics_process(5.0)
	Events.hunger_changed.disconnect(cb)
	assert_almost_eq(c.hunger, 0.5, 0.001)
	assert_gt(got.size(), 0)
	assert_almost_eq(got[-1], 0.5, 0.001)


func test_seeks_matching_stage_and_ignores_other() -> void:
	var c: Creature = _make(CreatureData.Feeds.FLOOR)
	_pellet(Vector2(100, 150), Food.SINKING)
	_pellet(Vector2(300, 100), Food.LANDED)
	c._physics_process(0.01)
	assert_gt(c.velocity.x, 90.0)
	assert_almost_eq(c.velocity.y, 0.0, 1.0)


func test_water_feeder_seeks_sinking() -> void:
	var c: Creature = _make(CreatureData.Feeds.WATER)
	_pellet(Vector2(100, 200), Food.LANDED)
	_pellet(Vector2(100, 0), Food.SINKING)
	c._physics_process(0.01)
	assert_lt(c.velocity.y, -90.0)


func test_ignores_pellet_outside_sense_radius() -> void:
	var c: Creature = _make()
	_pellet(Vector2(900, 100), Food.LANDED)
	c._physics_process(0.01)
	assert_lt(c.velocity.length(), c.data.speed * 0.9)


func test_wanders_slowly_with_nothing_in_range() -> void:
	var c: Creature = _make()
	c._physics_process(0.01)
	assert_gt(c.velocity.length(), 0.0)
	assert_lt(c.velocity.length(), c.data.speed)


func test_eats_and_refills_with_cap() -> void:
	var c: Creature = _make()
	c.hunger = 0.2
	var p: StubPellet = _pellet(Vector2(100 + 10 + 5, 100), Food.LANDED)
	c._physics_process(0.01)
	assert_true(p.taken)
	assert_eq(p.eaten_by[0], c.data.species)
	assert_almost_eq(c.hunger, 0.2 - 0.001 + rules.meal_fraction, 0.01)
	var q: StubPellet = _pellet(c.global_position, Food.LANDED)
	c._physics_process(0.01)
	assert_true(q.taken)
	assert_eq(c.hunger, 1.0)


func test_does_not_eat_beyond_reach() -> void:
	var c: Creature = _make()
	var p: StubPellet = _pellet(Vector2(100 + 10 + rules.eat_reach + 20, 100), Food.LANDED)
	c._physics_process(0.001)
	assert_false(p.taken)


func test_starves_once_then_frees() -> void:
	var c: Creature = _make()
	var count: Array[int] = [0]
	var cb: Callable = func(id: int, _s: StringName) -> void:
		if id == c.get_instance_id():
			count[0] += 1
	Events.creature_starved.connect(cb)
	c._physics_process(11.0)
	c._physics_process(0.1)
	c._physics_process(0.1)
	Events.creature_starved.disconnect(cb)
	assert_eq(count[0], 1)
	assert_lt(c.modulate.a, 1.0)
	c._physics_process(Creature.FADE_SECONDS + 0.1)
	assert_true(c.is_queued_for_deletion())


func test_collision_masks() -> void:
	var blocked: Creature = _make(CreatureData.Feeds.FLOOR, true)
	var free: Creature = _make(CreatureData.Feeds.WATER, false)
	assert_eq(blocked.collision_layer, Layers.CREATURES)
	assert_eq(blocked.collision_mask, Layers.WALLS | Layers.ROCKS)
	assert_eq(free.collision_layer, Layers.CREATURES)
	assert_eq(free.collision_mask, Layers.WALLS)
