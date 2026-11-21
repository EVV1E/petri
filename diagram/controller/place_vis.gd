@tool
extends Node2D

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	var color = Color.GREEN
	color.a = 0.5
	draw_circle(Vector2(0, 0), Place.RADIUS, color, false, 7, true)
