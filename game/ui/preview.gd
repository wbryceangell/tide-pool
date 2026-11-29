extends Control
## Preview of the HUD with sample species. Set `lost` for the lost overlay.

@export var lost: bool = false


func _ready() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.color = Color("1d4e5f")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var hud: Hud = (load(Scenes.HUD) as PackedScene).instantiate()
	add_child(hud)
	var list: Array[CreatureData] = []
	var samples: Array = [["Goby", Color("f2c14e"), BodyArt.Body.FISH, 4], ["Crab", Color("e0603a"), BodyArt.Body.CRAB, 3], ["Sea star", Color("c74b8b"), BodyArt.Body.STAR, 2]]
	for s: Array in samples:
		var d: CreatureData = CreatureData.new()
		d.species = StringName(s[0])
		d.display_name = s[0]
		d.color = s[1]
		d.body = s[2]
		d.start_count = s[3]
		list.append(d)
	hud.set_species(list, PoolRules.new())
	Events.tide_changed.emit(0.5)
	Events.food_ready_changed.emit(3, 5)
	Events.hunger_changed.emit(1, list[1].species, 0.1)
	if lost:
		Events.run_ended.emit(false, {list[0].species: 1, list[1].species: 0, list[2].species: 2})
