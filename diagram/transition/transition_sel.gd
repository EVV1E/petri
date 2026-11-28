@tool
extends Node2D
class_name TransitionSelection

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	const w: float = 5
	const r = Place.BOX_RADIUS
	var segs = int(floor((TAU * r) / 30))
	segs += (segs % 2)
	var a = TAU / segs
	
	for i in range(segs):
		if i % 2 == 1:
			continue
		draw_arc(Vector2.ZERO, r, i * a, (i + 1) * a, 10, Color.DIM_GRAY, w)
