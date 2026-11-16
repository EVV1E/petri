extends Camera2D

@export var ZOOM_SPEED = 0.15
@export var ZOOM_MIN = 0.1
@export var ZOOM_MAX = 1.0

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		const zoom_incr = 0.05
		var vs = get_viewport().get_visible_rect()
		var rel = event.position / vs.size - Vector2(0.5, 0.5)
		var z = max(zoom.x, zoom.y) # Zoom is always identical in xy anyways
		
		if event.button_index == MouseButton.MOUSE_BUTTON_WHEEL_UP:
			z *= (1 + zoom_incr)
			if z < ZOOM_MAX:
				position += rel * (vs.size / z * zoom_incr)
				zoom = Vector2(z, z)
		elif event.button_index == MouseButton.MOUSE_BUTTON_WHEEL_DOWN:
			var oz = z
			z = z / (1 + zoom_incr)
			if z > ZOOM_MIN:
				position -= rel * (vs.size / oz * zoom_incr)
				zoom = Vector2(z, z)
		else:
			return
		print(vs.size)

func _process(delta: float) -> void:
	pass
