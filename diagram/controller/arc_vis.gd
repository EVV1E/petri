@tool
extends Node2D

var start: Vertex = null:
	set(val):
		start = val
		queue_redraw()
var end_pos: Vector2 = Vector2.INF:
	set(val):
		end_pos = val
		queue_redraw()

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	if start == null or (not end_pos.is_finite()):
		return
	var color = Color.GREEN
	color.a = 0.5
	draw_line(start.position, end_pos, color, 5)
	_draw_arrow(color)

func _draw_arrow(color: Color):
	const size = 20
	var pos = start.position + (end_pos - start.position) / 2
	var off = (end_pos - start.position).normalized() * size
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	draw_colored_polygon(points, color)
