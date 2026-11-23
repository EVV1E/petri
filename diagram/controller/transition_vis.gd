@tool
extends Node2D

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var color = Color.GREEN
	color.a = 0.5
	
	var points = PackedVector2Array()
	points.append(Vector2(-Transition.WIDTH/2, -Transition.SIZE/2))
	points.append(Vector2( Transition.WIDTH/2, -Transition.SIZE/2))
	points.append(Vector2( Transition.WIDTH/2,  Transition.SIZE/2))
	points.append(Vector2(-Transition.WIDTH/2,  Transition.SIZE/2))
	draw_colored_polygon(points, color)
