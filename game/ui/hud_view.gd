class_name HudView
extends Control
## Draws the HUD's bar, dots and species row from the state its owner sets. Takes no mouse input.

const PANEL_COLOR: Color = Color(0.05, 0.1, 0.13, 0.6)
const FLASH_COLOR: Color = Color(0.9, 0.15, 0.15)
const BAR_HEIGHT: float = 14.0
const MARGIN: float = 16.0
const DOT_RADIUS: float = 9.0
const DOT_GAP: float = 10.0
const ICON_CELL: float = 96.0
const ICON_SIZE: float = 14.0
const FLASH_HZ: float = 3.0

var rules: PoolRules = PoolRules.new()
var species: Array[CreatureData] = []
var tide: float = 0.0
var ready_pellets: int = 0
var max_pellets: int = 5
var counts: Dictionary = {}
var flashing: Dictionary = {}
var clock: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	var text_color: Color = rules.pellet
	var w: float = size.x
	var h: float = size.y
	# Tide bar across the top.
	draw_rect(Rect2(0, 0, w, BAR_HEIGHT), PANEL_COLOR)
	draw_rect(Rect2(0, 0, w * clampf(tide, 0.0, 1.0), BAR_HEIGHT), rules.shallow_water)
	# Pellet dots at the bottom left.
	var dots_w: float = max_pellets * (DOT_RADIUS * 2.0 + DOT_GAP) + DOT_GAP
	draw_rect(Rect2(MARGIN, h - MARGIN - DOT_RADIUS * 2.0 - DOT_GAP, dots_w, DOT_RADIUS * 2.0 + DOT_GAP * 2.0), PANEL_COLOR)
	for i: int in max_pellets:
		var c: Vector2 = Vector2(MARGIN + DOT_GAP + DOT_RADIUS + i * (DOT_RADIUS * 2.0 + DOT_GAP), h - MARGIN - DOT_RADIUS)
		if i < ready_pellets:
			draw_circle(c, DOT_RADIUS, text_color)
		else:
			draw_arc(c, DOT_RADIUS - 1.0, 0.0, TAU, 24, text_color, 2.0)
	# Species row at the top right.
	if species.is_empty():
		return
	var row_w: float = ICON_CELL * species.size()
	var x0: float = w - MARGIN - row_w
	draw_rect(Rect2(x0, BAR_HEIGHT + 8.0, row_w, 44.0), PANEL_COLOR)
	var font: Font = ThemeDB.fallback_font
	var blink_on: bool = int(clock * FLASH_HZ * 2.0) % 2 == 0
	for i: int in species.size():
		var d: CreatureData = species[i]
		var cx: float = x0 + i * ICON_CELL + 36.0
		var cy: float = BAR_HEIGHT + 30.0
		var color: Color = d.color
		if flashing.get(d.species, false) and blink_on:
			color = FLASH_COLOR
		var scale_f: float = ICON_SIZE / maxf(d.body_radius, 1.0)
		draw_set_transform(Vector2(cx, cy), 0.0, Vector2(scale_f, scale_f))
		BodyArt.draw(self, d.body, Vector2.ZERO, d.body_radius, color)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_string(font, Vector2(cx + 26.0, cy + 7.0), str(counts.get(d.species, 0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 22, text_color)
