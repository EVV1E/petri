@tool
extends Vertex
class_name Transition

const SIZE: float = 2 * Place.RADIUS
const WIDTH: float = SIZE / 4

func _ready() -> void:
	super._ready()

func _process(delta: float) -> void:
	pass

func _draw() -> void:
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	
	var points = PackedVector2Array()
	points.append(Vector2(-WIDTH/2, -SIZE/2))
	points.append(Vector2( WIDTH/2, -SIZE/2))
	points.append(Vector2( WIDTH/2,  SIZE/2))
	points.append(Vector2(-WIDTH/2,  SIZE/2))
	draw_colored_polygon(points, color)
	
	_draw_label()
