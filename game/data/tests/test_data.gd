extends GutTest
## Checks the species and rules data against the GDD's numbers. Reads files by field, never by id.

const SPECIES_COUNT: int = 3
const START_TOTAL: int = 9
const EPS: float = 0.01


func _load_creatures() -> Array[CreatureData]:
	var result: Array[CreatureData] = []
	var dir: DirAccess = DirAccess.open(Scenes.CREATURE_DIR)
	assert_not_null(dir, "CREATURE_DIR opens")
	if dir == null:
		return result
	for file: String in dir.get_files():
		if file.ends_with(".tres"):
			var res: Resource = load(Scenes.CREATURE_DIR + file)
			if res is CreatureData:
				result.append(res)
	return result


func _find_by_speed(list: Array[CreatureData], value: float) -> CreatureData:
	for c: CreatureData in list:
		if is_equal_approx(c.speed, value):
			return c
	return null


func test_three_species_load() -> void:
	assert_eq(_load_creatures().size(), SPECIES_COUNT)


func test_exactly_one_species_feeds_from_water() -> void:
	var water: int = 0
	for c: CreatureData in _load_creatures():
		if c.feeds == CreatureData.Feeds.WATER:
			water += 1
	assert_eq(water, 1)


func test_start_counts_sum_to_nine() -> void:
	var total: int = 0
	for c: CreatureData in _load_creatures():
		total += c.start_count
	assert_eq(total, START_TOTAL)


func test_slowest_species_has_longest_hunger() -> void:
	var list: Array[CreatureData] = _load_creatures()
	var slowest: CreatureData = null
	for c: CreatureData in list:
		if slowest == null or c.speed < slowest.speed:
			slowest = c
	assert_not_null(slowest)
	if slowest == null:
		return
	for c: CreatureData in list:
		assert_true(slowest.hunger_seconds >= c.hunger_seconds, "slowest hungers longest")


func test_goby_numbers() -> void:
	var goby: CreatureData = _find_by_speed(_load_creatures(), 220.0)
	assert_not_null(goby)
	if goby == null:
		return
	assert_eq(goby.feeds, CreatureData.Feeds.WATER)
	assert_eq(goby.start_count, 4)
	assert_almost_eq(goby.hunger_seconds, 20.0, EPS)
	assert_almost_eq(goby.sense_radius, 300.0, EPS)
	assert_false(goby.blocked_by_rocks)
	assert_eq(goby.body, BodyArt.Body.FISH)
	assert_almost_eq(goby.body_radius, 10.0, EPS)
	assert_eq(goby.spawn_center, Vector2(640, 300))
	assert_almost_eq(goby.spawn_spread, 150.0, EPS)


func test_hermit_crab_numbers() -> void:
	var crab: CreatureData = _find_by_speed(_load_creatures(), 90.0)
	assert_not_null(crab)
	if crab == null:
		return
	assert_eq(crab.feeds, CreatureData.Feeds.FLOOR)
	assert_eq(crab.start_count, 3)
	assert_almost_eq(crab.hunger_seconds, 30.0, EPS)
	assert_almost_eq(crab.sense_radius, 200.0, EPS)
	assert_true(crab.blocked_by_rocks)
	assert_eq(crab.body, BodyArt.Body.CRAB)
	assert_almost_eq(crab.body_radius, 16.0, EPS)
	assert_eq(crab.spawn_center, Vector2(280, 520))
	assert_almost_eq(crab.spawn_spread, 70.0, EPS)


func test_sea_star_numbers() -> void:
	var star: CreatureData = _find_by_speed(_load_creatures(), 25.0)
	assert_not_null(star)
	if star == null:
		return
	assert_eq(star.feeds, CreatureData.Feeds.FLOOR)
	assert_eq(star.start_count, 2)
	assert_almost_eq(star.hunger_seconds, 45.0, EPS)
	assert_almost_eq(star.sense_radius, 120.0, EPS)
	assert_true(star.blocked_by_rocks)
	assert_eq(star.body, BodyArt.Body.STAR)
	assert_almost_eq(star.body_radius, 18.0, EPS)
	assert_eq(star.spawn_center, Vector2(1040, 560))
	assert_almost_eq(star.spawn_spread, 50.0, EPS)


func test_pool_rules_numbers() -> void:
	var rules: PoolRules = load(Scenes.RULES) as PoolRules
	assert_not_null(rules, "RULES loads as PoolRules")
	if rules == null:
		return
	assert_almost_eq(rules.run_seconds, 90.0, EPS)
	assert_almost_eq(rules.wash_in_seconds, 10.0, EPS)
	assert_eq(rules.pellet_max, 5)
	assert_almost_eq(rules.pellet_refill_seconds, 2.0, EPS)
	assert_almost_eq(rules.sink_seconds, 3.0, EPS)
	assert_almost_eq(rules.rot_seconds, 10.0, EPS)
	assert_almost_eq(rules.meal_fraction, 0.6, EPS)
	assert_almost_eq(rules.low_hunger_fraction, 0.25, EPS)
	assert_true(rules.deep_water.is_equal_approx(Color("1d4e5f")), "deep_water colour")
	assert_true(rules.shallow_water.is_equal_approx(Color("3f8f9a")), "shallow_water colour")
	assert_true(rules.rock.is_equal_approx(Color("5b5249")), "rock colour")
	assert_true(rules.pellet.is_equal_approx(Color("f4ecd6")), "pellet colour")
