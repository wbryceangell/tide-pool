extends Node2D
## Shows one of each body over the deep water colour, for screenshots.


func _ready() -> void:
	var rules := PoolRules.new()
	var bg := ColorRect.new()
	bg.color = rules.deep_water
	bg.size = Vector2(1280, 720)
	add_child(bg)
	var colors: Array[Color] = [Color("e8913a"), Color("c8553d"), Color("e2b7c4")]
	var bodies: Array = [BodyArt.Body.FISH, BodyArt.Body.CRAB, BodyArt.Body.STAR]
	for i: int in 3:
		var d := CreatureData.new()
		d.body = bodies[i]
		d.color = colors[i]
		d.body_radius = 30.0
		d.hunger_seconds = 120.0
		d.speed = 5.0
		var c: Creature = (load(Scenes.CREATURE) as PackedScene).instantiate()
		c.setup(d, rules)
		c.position = Vector2(400 + i * 240, 360)
		add_child(c)
