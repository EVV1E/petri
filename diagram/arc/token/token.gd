@tool
extends PathFollow2D
class_name Token

const RADIUS = 15

var delay: float = 0
var has_started: bool = false
var has_arrived: bool = false

signal started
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
		if not has_started:
			started.emit()
			has_started = true
	var done = is_equal_approx(progress_ratio, 1.0)
	if done and not has_arrived:
		arrived.emit()
		has_arrived = true
	return done
