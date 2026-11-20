@tool
extends PathFollow2D

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _draw() -> void:
	const dot_size = 10
	
	draw_circle(Vector2(0, 0), dot_size, Color.BLACK, true, -1, false)
