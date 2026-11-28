@tool
extends Node2D
class_name ArcSelection

@onready var arc: Arc = get_parent()
var curve: Curve2D = null

func _ready() -> void:
	arc.curve_updated.connect(_update_curve)
	queue_redraw()

func _update_curve(c: Curve2D):
	curve = c
	queue_redraw()

func _draw() -> void:
	if curve == null:
		return
	
	var points = curve.get_baked_points()
	if points.size() < 2:
		return
	
	const off = 15
	var accum: float = 0
	
	var l = curve.get_baked_length()
	var segs = int(floor(l / 30)) # around 30px per segment
	segs += (1 - segs % 2) # ensure segment number odd
	var slen = l / segs # actual segment length
	
	for i in range(1, points.size()):
		var p1 = points[i - 1]
		var p2 = points[i]
		var norm = (p2 - p1).normalized()
		var t = norm.rotated(PI / 2) * off
		
		if int(floor(accum / slen)) % 2 == 1:
			draw_line(p1 - t, p2 - t + norm * 2, Color.DIM_GRAY, 5)
			draw_line(p1 + t, p2 + t + norm * 2, Color.DIM_GRAY, 5)
		
		accum += (p1 - p2).length()
	
	const cap_points = 10
	_draw_cap(points[0], points[1], cap_points, off)
	_draw_cap(points[points.size() - 1], points[points.size() - 2], cap_points, off)

func _draw_cap(segm_from: Vector2, segm_to: Vector2, cap_points: int, radius: float):
	var norm = (segm_to - segm_from).normalized()
	var last = Vector2.ZERO
	for i in range(cap_points + 1):
		var p2 = segm_from + norm.rotated(PI / 2 + (PI / cap_points * i)) * radius
		if i == 0:
			last = p2
			continue
		var p1 = last 
		var d = (p2 - p1).normalized() * 0.5
		draw_line(p1 - d, p2 + d, Color.DIM_GRAY, 5)
		last = p2
	
	const extra_len = 10
	var off = norm.rotated(PI / 2) * radius
	draw_line(segm_from + off, segm_from + off + extra_len * norm, Color.DIM_GRAY, 5)
	draw_line(segm_from - off, segm_from - off + extra_len * norm, Color.DIM_GRAY, 5)
