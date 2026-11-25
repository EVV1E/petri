@tool
extends Node2D

var rotate_handle_hovered: bool = false:
	set(val):
		rotate_handle_hovered = val
		queue_redraw()

var draw_outline: bool = true:
	set(val):
		draw_outline = val
		queue_redraw()

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	const w: float = 5
	const r = Place.BOX_RADIUS
	var segs = int(floor((TAU * r) / 30))
	segs += (segs % 2)
	var a = TAU / segs
	
	if draw_outline:
		for i in range(segs):
			if i % 2 == 1:
				continue
			draw_arc(Vector2.ZERO, r, i * a, (i + 1) * a, 10, Color.DIM_GRAY, w)
	
	var handle_color = Color.DIM_GRAY if !rotate_handle_hovered else Color.GRAY
	_draw_handle(r - 20,  0, handle_color)
	_draw_handle(r - 20, PI, handle_color)

func _draw_handle(radius: float, angle: float, color: Color):
	var asize = PI * 0.45
	draw_arc(Vector2.ZERO, radius, angle - asize/2, angle + asize/2, 50, color, 15)
	#_draw_arrow(radius, angle - asize/2, 17, -1, color)
	_draw_arrow(radius, angle + asize/2, 17,  1, color)

func _draw_arrow(radius: float, angle: float, size: float, dir: float, color: Color):
	var pos = radius * Vector2.RIGHT.rotated(angle)
	var off = size * dir * Vector2.DOWN.rotated(angle)
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	draw_colored_polygon(points, color)
