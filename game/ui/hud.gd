class_name Hud
extends CanvasLayer
## The pool HUD and results overlay. Reads only Events signals; see README.

const WON_TEXT: String = "The tide returns"
const LOST_TEXT: String = "The pool went quiet"
const AGAIN_TEXT: String = "Click to play again"

var rules: PoolRules = PoolRules.new()
var species_list: Array[CreatureData] = []
var tide_fraction: float = 0.0
var ready_count: int = 0
var max_ready: int = 5
var counts: Dictionary = {}
## creature id -> species id, for creatures currently below the low-hunger fraction.
var low_creatures: Dictionary = {}

var _view: HudView
var _overlay: Control
var _title: Label
var _survivors: Label
var _again: Label


func _ready() -> void:
	_build()
	var loaded_rules: PoolRules = PoolRules.new()
	if ResourceLoader.exists(Scenes.RULES):
		var r: Resource = load(Scenes.RULES)
		if r is PoolRules:
			loaded_rules = r
	set_species(_load_species(), loaded_rules)
	Events.run_started.connect(_on_run_started)
	Events.food_ready_changed.connect(_on_food_ready_changed)
	Events.hunger_changed.connect(_on_hunger_changed)
	Events.creature_starved.connect(_on_creature_starved)
	Events.species_count_changed.connect(_on_species_count_changed)
	Events.tide_changed.connect(_on_tide_changed)
	Events.run_ended.connect(_on_run_ended)


func _process(delta: float) -> void:
	_view.clock += delta
	if not low_creatures.is_empty():
		_view.queue_redraw()


## Sets the species the HUD shows and the rules it reads. Counts start at each species' start_count.
func set_species(list: Array[CreatureData], new_rules: PoolRules) -> void:
	_build()
	species_list = list
	rules = new_rules
	max_ready = rules.pellet_max
	ready_count = max_ready
	counts.clear()
	low_creatures.clear()
	for d: CreatureData in species_list:
		counts[d.species] = d.start_count
	_sync()


## True while any living member of the species is below the rules' low_hunger_fraction.
func is_flashing(species: StringName) -> bool:
	for id: Variant in low_creatures:
		if low_creatures[id] == species:
			return true
	return false


func overlay_visible() -> bool:
	return _overlay.visible


func overlay_title() -> String:
	return _title.text


func overlay_survivors() -> String:
	return _survivors.text


func overlay_again() -> String:
	return _again.text


func _load_species() -> Array[CreatureData]:
	var list: Array[CreatureData] = []
	var dir: DirAccess = DirAccess.open(Scenes.CREATURE_DIR)
	if dir == null:
		return list
	var files: PackedStringArray = dir.get_files()
	files.sort()
	for f: String in files:
		var file_name: String = f.trim_suffix(".remap")
		if not file_name.ends_with(".tres"):
			continue
		var res: Resource = load(Scenes.CREATURE_DIR.path_join(file_name))
		if res is CreatureData:
			list.append(res)
	return list


func _build() -> void:
	if _view != null:
		return
	_view = HudView.new()
	add_child(_view)
	_overlay = Control.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.03, 0.07, 0.09, 0.7)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)
	var box: VBoxContainer = VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	_overlay.add_child(box)
	_title = _make_label(48)
	_survivors = _make_label(26)
	_again = _make_label(22)
	_again.text = AGAIN_TEXT
	box.add_child(_title)
	box.add_child(_survivors)
	box.add_child(_again)


func _make_label(font_size: int) -> Label:
	var l: Label = Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", rules.pellet)
	return l


func _sync() -> void:
	_view.rules = rules
	_view.species = species_list
	_view.tide = tide_fraction
	_view.ready_pellets = ready_count
	_view.max_pellets = max_ready
	_view.counts = counts
	_view.flashing = _flash_map()
	for l: Label in [_title, _survivors, _again]:
		l.add_theme_color_override("font_color", rules.pellet)
	_view.queue_redraw()


func _flash_map() -> Dictionary:
	var m: Dictionary = {}
	for id: Variant in low_creatures:
		m[low_creatures[id]] = true
	return m


func _name_of(species: StringName) -> String:
	for d: CreatureData in species_list:
		if d.species == species:
			return d.display_name if d.display_name != "" else String(species)
	return String(species)


func _on_run_started() -> void:
	_overlay.visible = false
	tide_fraction = 0.0
	low_creatures.clear()
	for d: CreatureData in species_list:
		counts[d.species] = d.start_count
	_sync()


func _on_food_ready_changed(ready: int, max_pellets: int) -> void:
	ready_count = ready
	max_ready = max_pellets
	_sync()


func _on_hunger_changed(creature_id: int, species: StringName, fraction: float) -> void:
	if fraction < rules.low_hunger_fraction:
		low_creatures[creature_id] = species
	else:
		low_creatures.erase(creature_id)
	_sync()


func _on_creature_starved(creature_id: int, _species: StringName) -> void:
	low_creatures.erase(creature_id)
	_sync()


func _on_species_count_changed(species: StringName, count: int) -> void:
	counts[species] = count
	_sync()


func _on_tide_changed(fraction: float) -> void:
	tide_fraction = fraction
	_sync()


func _on_run_ended(won: bool, survivors: Dictionary) -> void:
	_title.text = WON_TEXT if won else LOST_TEXT
	var lines: PackedStringArray = []
	for sp: Variant in survivors:
		lines.append("%s: %d" % [_name_of(sp), int(survivors[sp])])
	_survivors.text = "\n".join(lines)
	_overlay.visible = true
