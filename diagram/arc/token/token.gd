@tool
extends PathFollow2D
class_name Token

const RADIUS = 15

var delay: float = 0

signal arrived

func _ready() -> void:
	pass

func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Color.BLACK, true, -1, false)

func move(delta: float, speed: float) -> bool:
	var diff = speed * delta
	if delay > 0:
		delay -= diff
	else:
		progress += diff
	return is_equal_approx(progress_ratio, 1.0)

func _finish():
	arrived.emit()
