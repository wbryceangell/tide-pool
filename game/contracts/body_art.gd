class_name BodyArt
extends RefCounted
## Draws a creature's body with plain shapes, so the pool and the HUD icons look the same.
## Call from a CanvasItem's _draw(): BodyArt.draw(self, data.body, Vector2.ZERO, data.body_radius, data.color, facing)

enum Body { FISH, CRAB, STAR }

const OUTLINE: Color = Color(0, 0, 0, 0.35)


static func draw(canvas: CanvasItem, body: Body, at: Vector2, radius: float, color: Color, facing: Vector2 = Vector2.RIGHT) -> void:
	var dir: Vector2 = facing.normalized() if facing.length() > 0.01 else Vector2.RIGHT
	match body:
		Body.FISH:
			_fish(canvas, at, radius, color, dir)
		Body.CRAB:
			_crab(canvas, at, radius, color, dir)
		Body.STAR:
			_star(canvas, at, radius, color, dir)


static func _fish(canvas: CanvasItem, at: Vector2, r: float, color: Color, dir: Vector2) -> void:
	var side: Vector2 = dir.orthogonal()
	var points: PackedVector2Array = []
	for i: int in 16:
		var a: float = TAU * i / 16.0
		points.append(at + dir * cos(a) * r * 1.6 + side * sin(a) * r * 0.8)
	var tail_root: Vector2 = at - dir * r * 1.4
	canvas.draw_colored_polygon(PackedVector2Array([tail_root, tail_root - dir * r + side * r * 0.8, tail_root - dir * r - side * r * 0.8]), color.darkened(0.2))
	canvas.draw_colored_polygon(points, color)
	canvas.draw_circle(at + dir * r * 0.9 + side * r * 0.25, r * 0.18, Color.BLACK)


static func _crab(canvas: CanvasItem, at: Vector2, r: float, color: Color, dir: Vector2) -> void:
	var side: Vector2 = dir.orthogonal()
	for s: float in [-1.0, 1.0]:
		var claw: Vector2 = at + dir * r * 1.1 + side * s * r * 0.8
		canvas.draw_line(at + side * s * r * 0.5, claw, color.darkened(0.3), r * 0.25)
		canvas.draw_circle(claw, r * 0.35, color.darkened(0.15))
	canvas.draw_circle(at, r, color)
	canvas.draw_arc(at, r * 0.6, 0.0, TAU * 0.8, 16, OUTLINE, r * 0.15)
	canvas.draw_arc(at, r * 0.3, 0.0, TAU * 0.8, 12, OUTLINE, r * 0.12)


static func _star(canvas: CanvasItem, at: Vector2, r: float, color: Color, dir: Vector2) -> void:
	var points: PackedVector2Array = []
	var start: float = dir.angle()
	for i: int in 10:
		var reach: float = r if i % 2 == 0 else r * 0.45
		points.append(at + Vector2.from_angle(start + TAU * i / 10.0) * reach)
	canvas.draw_colored_polygon(points, color)
	canvas.draw_circle(at, r * 0.2, color.lightened(0.25))
