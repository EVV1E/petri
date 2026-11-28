@tool
extends Node2D
class_name PlaceSelection

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	const w: float = 5
	const r = Place.BOX_RADIUS
	
	draw_dashed_line(Vector2(-r, -r + w/2), Vector2( r, -r + w/2), Color.DIM_GRAY, w, 30)
	draw_dashed_line(Vector2(-r,  r - w/2), Vector2( r,  r - w/2), Color.DIM_GRAY, w, 30)
	draw_dashed_line(Vector2(-r + w/2, -r), Vector2(-r + w/2,  r), Color.DIM_GRAY, w, 30)
	draw_dashed_line(Vector2( r - w/2, -r), Vector2( r - w/2,  r), Color.DIM_GRAY, w, 30)
