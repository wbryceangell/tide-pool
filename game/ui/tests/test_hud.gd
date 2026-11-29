extends GutTest

var hud: Hud
var rules: PoolRules
var list: Array[CreatureData]


func before_each() -> void:
	rules = PoolRules.new()
	list = []
	for n: String in ["a", "b"]:
		var d: CreatureData = CreatureData.new()
		d.species = StringName(n)
		d.display_name = n.to_upper() + " name"
		d.start_count = 3
		list.append(d)
	hud = (load(Scenes.HUD) as PackedScene).instantiate()
	add_child_autofree(hud)
	hud.set_species(list, rules)


func test_tide_fill() -> void:
	Events.tide_changed.emit(0.5)
	assert_eq(hud.tide_fraction, 0.5)
	assert_eq(hud._view.tide, 0.5)


func test_dots() -> void:
	Events.food_ready_changed.emit(2, 5)
	assert_eq(hud.ready_count, 2)
	assert_eq(hud.max_ready, 5)
	assert_eq(hud._view.ready_pellets, 2)


func test_counts() -> void:
	Events.species_count_changed.emit(list[0].species, 1)
	assert_eq(hud.counts[list[0].species], 1)
	assert_eq(hud.counts[list[1].species], 3)


func test_flash_on_and_off() -> void:
	var sp: StringName = list[0].species
	Events.hunger_changed.emit(7, sp, rules.low_hunger_fraction * 0.5)
	assert_true(hud.is_flashing(sp))
	assert_false(hud.is_flashing(list[1].species))
	Events.hunger_changed.emit(7, sp, 1.0)
	assert_false(hud.is_flashing(sp))


func test_flash_two_members_and_starved() -> void:
	var sp: StringName = list[0].species
	Events.hunger_changed.emit(1, sp, 0.0)
	Events.hunger_changed.emit(2, sp, 0.0)
	Events.creature_starved.emit(1, sp)
	assert_true(hud.is_flashing(sp))
	Events.creature_starved.emit(2, sp)
	assert_false(hud.is_flashing(sp))


func test_overlay_won_lost_and_hide() -> void:
	assert_false(hud.overlay_visible())
	Events.run_ended.emit(true, {list[0].species: 2, list[1].species: 1})
	assert_true(hud.overlay_visible())
	assert_eq(hud.overlay_title(), "The tide returns")
	assert_string_contains(hud.overlay_survivors(), "A name: 2")
	assert_string_contains(hud.overlay_survivors(), "B name: 1")
	assert_eq(hud.overlay_again(), "Click to play again")
	Events.run_started.emit()
	assert_false(hud.overlay_visible())
	Events.run_ended.emit(false, {})
	assert_eq(hud.overlay_title(), "The pool went quiet")
	assert_true(hud.overlay_visible())


func test_takes_no_mouse() -> void:
	for n: Node in hud.find_children("*", "Control", true, false):
		assert_eq((n as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE)
