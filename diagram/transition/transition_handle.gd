@tool
extends Node2D
class_name TransitionHandle

var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	const r = Place.BOX_RADIUS
	var color = Color.DIM_GRAY if !hovered else Color.GRAY
	_draw_handle(r - 20,  0, color)
	_draw_handle(r - 20, PI, color)

func _draw_handle(radius: float, angle: float, color: Color):
	var asize = PI * 0.45
	draw_arc(Vector2.ZERO, radius, angle - asize/2, angle + asize/2, 50, color, 15)
	_draw_arrow(radius, angle + asize/2, 17,  1, color)

func _draw_arrow(radius: float, angle: float, size: float, dir: float, color: Color):
	var pos = radius * Vector2.RIGHT.rotated(angle)
	var off = size * dir * Vector2.DOWN.rotated(angle)
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	draw_colored_polygon(points, color)
