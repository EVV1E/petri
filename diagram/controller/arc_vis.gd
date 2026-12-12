@tool
extends Node2D

var start_pos: Vector2 = Vector2.INF:
	set(val):
		start_pos = val
		queue_redraw()
var end_pos: Vector2 = Vector2.INF:
	set(val):
		end_pos = val
		queue_redraw()
var connectable: bool = false:
	set(val):
		connectable = val
		queue_redraw()

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	if (not start_pos.is_finite()) or (not end_pos.is_finite()):
		return
	var color = Color.GREEN
	color.a = 0.5
	if connectable:
		draw_line(start_pos, end_pos, color, 5)
	else:
		draw_dashed_line(start_pos, end_pos, color, 5, 10)
	_draw_arrow(color)

func _draw_arrow(color: Color):
	const size = 20
	var pos = start_pos + (end_pos - start_pos) / 2
	var off = (end_pos - start_pos).normalized() * size
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	draw_colored_polygon(points, color)
