extends Camera2D
class_name CameraCtrl

@onready var vp: Viewport = get_viewport()
@export var mouse_zoom_step: float = 0.1
@export var zoom_max: float = 10
@export var zoom_min: float = 0.1

func _ready() -> void:
	pass

func vp_size() -> Vector2:
	return vp.get_visible_rect().size

func world_position(pos: Vector2) -> Vector2:
	var sz = vp_size()
	return position + (pos - sz / 2) / zoom

func mouse_world_position() -> Vector2:
	return world_position(vp.get_mouse_position())

func do_zoom(pos: Vector2, factor: float):
	var z = max(zoom.x, zoom.y) * factor
	if z < zoom_min or z > zoom_max:
		return
	
	var sz = vp_size()
	position += (pos - sz / 2) / z * (factor - 1)
	zoom = Vector2(z, z)

func mouse_zoom_in():
	do_zoom(vp.get_mouse_position(), 1 + mouse_zoom_step)

func mouse_zoom_out():
	do_zoom(vp.get_mouse_position(), 1 / (1 + mouse_zoom_step))
