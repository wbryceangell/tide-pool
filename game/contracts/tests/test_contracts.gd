extends GutTest
## The contract shapes stay tunable: every int and float field carries a range hint.

const SIGNALS: Array[StringName] = [
	&"run_started", &"food_dropped", &"food_ready_changed", &"food_eaten", &"hunger_changed",
	&"creature_starved", &"species_count_changed", &"tide_changed", &"run_ended",
]


func _assert_ranged(res: Resource) -> void:
	for prop: Dictionary in res.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		if prop.type == TYPE_INT or prop.type == TYPE_FLOAT:
			if prop.hint == PROPERTY_HINT_ENUM:
				continue
			assert_eq(prop.hint, PROPERTY_HINT_RANGE, "%s.%s needs a range hint" % [res.get_script().get_global_name(), prop.name])


func test_creature_data_is_ranged() -> void:
	_assert_ranged(CreatureData.new())


func test_pool_rules_are_ranged() -> void:
	_assert_ranged(PoolRules.new())


func test_events_has_every_signal() -> void:
	for sig: StringName in SIGNALS:
		assert_true(Events.has_signal(sig), "Events.%s" % sig)
