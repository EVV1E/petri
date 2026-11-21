extends Camera2D
class_name CameraCtrl

@onready var vp: Viewport = get_viewport()
@export var mouse_zoom_step: float = 0.1
@export var zoom_max: float = 10
@export var zoom_min: float = 0.1

func _ready() -> void:
	pass

func mouse_world_position() -> Vector2:
	return vp.canvas_transform.affine_inverse() * vp.get_mouse_position()

func vp_size() -> Vector2:
	return vp.get_visible_rect().size

func _mouse_pos_rel() -> Vector2:
	get_viewport_rect()
	var m_world = mouse_world_position()
	var m_rel = m_world - position + vp_size() / 2
	return m_rel / Vector2(vp_size())

func mouse_zoom_in() -> void:
	var z = max(zoom.x, zoom.y) * (1 + mouse_zoom_step)
	if z > zoom_max:
		return
	
	zoom = Vector2(z, z)
	var rel = _mouse_pos_rel() - Vector2(0.5, 0.5)
	position += rel * (vp_size() * mouse_zoom_step)

func mouse_zoom_out() -> void:
	var z = max(zoom.x, zoom.y) / (1 + mouse_zoom_step)
	if z < zoom_min:
		return
	
	var rel = _mouse_pos_rel() - Vector2(0.5, 0.5)
	var npos = position - rel * (vp_size() * mouse_zoom_step)
	
	position = npos
	zoom = Vector2(z, z)
