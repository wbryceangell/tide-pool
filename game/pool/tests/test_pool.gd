extends GutTest

var pool: Pool


func before_each() -> void:
	pool = (load(Scenes.POOL) as PackedScene).instantiate()
	add_child_autofree(pool)


func _count(species: StringName) -> int:
	var n: int = 0
	for c: Node in pool.creature_nodes():
		if (c as Creature).data.species == species:
			n += 1
	return n


func _starve_species(d: CreatureData) -> void:
	for c: Node in pool.creature_nodes():
		if (c as Creature).data.species == d.species:
			(c as Creature)._physics_process(1000.0)


func test_spawns_start_count_of_every_species_on_circle() -> void:
	assert_gt(pool.species_list.size(), 0)
	for d: CreatureData in pool.species_list:
		assert_eq(_count(d.species), d.start_count)
		for c: Node in pool.creature_nodes():
			var cr: Creature = c as Creature
			if cr.data.species == d.species:
				assert_almost_eq(cr.position.distance_to(d.spawn_center), d.spawn_spread, 0.01)


func test_run_started_and_counts_emitted() -> void:
	watch_signals(Events)
	pool.start_run()
	assert_signal_emitted(Events, "run_started")
	assert_signal_emit_count(Events, "species_count_changed", pool.species_list.size())


func test_walls_and_rocks_on_layers() -> void:
	var walls: int = 0
	var rocks: int = 0
	for n: Node in pool.get_children():
		if n is StaticBody2D:
			if (n as StaticBody2D).collision_layer == Layers.WALLS:
				walls += 1
			elif (n as StaticBody2D).collision_layer == Layers.ROCKS:
				rocks += 1
	assert_eq(walls, 4)
	assert_eq(rocks, 2)


func test_drop_in_water_and_none_on_rock() -> void:
	watch_signals(Events)
	assert_false(pool.drop_food(Vector2(480, 260)))
	assert_false(pool.drop_food(Vector2(10, 10)))
	assert_signal_not_emitted(Events, "food_dropped")
	assert_true(pool.drop_food(Vector2(640, 360)))
	assert_signal_emitted(Events, "food_dropped")
	assert_signal_emitted(Events, "food_ready_changed")
	assert_eq(get_tree().get_nodes_in_group(Food.GROUP).size(), 1)


func test_pellet_cap_and_refill() -> void:
	var max_ready: int = pool.rules.pellet_max
	for i: int in max_ready:
		assert_true(pool.drop_food(Vector2(640, 360)))
	assert_false(pool.drop_food(Vector2(640, 360)))
	assert_eq(pool.ready_pellets, 0)
	pool._process(pool.rules.pellet_refill_seconds + 0.01)
	assert_eq(pool.ready_pellets, 1)
	assert_true(pool.drop_food(Vector2(700, 360)))


func test_pellet_sinks_lands_rots() -> void:
	pool.drop_food(Vector2(640, 360))
	var p: Pellet = get_tree().get_nodes_in_group(Food.GROUP)[0]
	assert_eq(p.stage, Food.SINKING)
	var big: float = p.sink_progress()
	p._process(pool.rules.sink_seconds * 0.5)
	assert_eq(p.stage, Food.SINKING)
	assert_gt(p.sink_progress(), big)
	p._process(pool.rules.sink_seconds)
	assert_eq(p.stage, Food.LANDED)
	p._process(pool.rules.rot_seconds - 0.1)
	assert_true(p.is_in_group(Food.GROUP))
	p._process(0.2)
	assert_false(p.is_in_group(Food.GROUP))
	assert_true(p.is_queued_for_deletion())


func test_pellet_single_eat() -> void:
	pool.drop_food(Vector2(640, 360))
	var p: Pellet = get_tree().get_nodes_in_group(Food.GROUP)[0]
	watch_signals(Events)
	assert_true(p.try_eat(&"a"))
	assert_false(p.try_eat(&"b"))
	assert_signal_emit_count(Events, "food_eaten", 1)


func test_tide_runs_zero_to_one() -> void:
	watch_signals(Events)
	pool._process(pool.rules.run_seconds * 0.5)
	assert_almost_eq(pool.tide_fraction(), 0.5, 0.001)
	assert_signal_emitted_with_parameters(Events, "tide_changed", [0.5])


func test_win_when_tide_full() -> void:
	watch_signals(Events)
	pool._process(pool.rules.run_seconds + 1.0)
	assert_signal_emitted(Events, "run_ended")
	var args: Array = get_signal_parameters(Events, "run_ended")
	assert_true(args[0])
	assert_eq((args[1] as Dictionary).size(), pool.species_list.size())
	assert_false(pool.running)


func test_lose_when_species_gone_and_restart() -> void:
	watch_signals(Events)
	_starve_species(pool.species_list[0])
	assert_signal_emitted(Events, "run_ended")
	var args: Array = get_signal_parameters(Events, "run_ended")
	assert_false(args[0])
	assert_eq((args[1] as Dictionary)[pool.species_list[0].species], 0)
	assert_false(pool.drop_food(Vector2(640, 360)))
	pool.start_run()
	assert_true(pool.running)
	assert_eq(_count(pool.species_list[0].species), pool.species_list[0].start_count)
