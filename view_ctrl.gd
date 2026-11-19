extends Node
class_name ViewCtrl

@onready var vp: SubViewport = get_viewport() as SubViewport
@export var position: Vector2 = Vector2(0, 0):
	set(val):
		position = val
		_on_position_changed()
@export var zoom: float = 1.0:
	set(val):
		if is_zero_approx(val) or val < 0 or val > zoom_max or val < zoom_min:
			return
		zoom = val
		_on_zoom_changed()
@export var mouse_zoom_step: float = 0.1
@export var zoom_max: float = 10
@export var zoom_min: float = 0.1
@export var area_bounds: Rect2 = Rect2(-100, -100, 200, 200)
@export var enable_area_bounds: bool = true

enum ZoomType { VIEWPORT_SIZE, CANVAS_SCALE }
@export var zoom_type: ZoomType = ZoomType.VIEWPORT_SIZE

func _ready() -> void:
	_window_size_changed()
	vp.size_2d_override_stretch = true
	vp.msaa_2d = Viewport.MSAA_2X
	get_window().size_changed.connect(_window_size_changed)
	_on_zoom_changed()
	_on_position_changed()

func vp_size() -> Vector2:
	return Vector2(vp.size) / zoom

func vp_rect() -> Rect2:
	var sz = vp_size()
	return Rect2(position - sz / 2, sz)

func _vp_rect_for_params(pos: Vector2, z: float) -> Rect2:
	var sz = Vector2(vp.size / z)
	return Rect2(pos - sz / 2, sz)

func _process(delta: float) -> void:
	pass

func _window_size_changed() -> void:
	vp.size = get_window().size
	_on_zoom_changed()

func _build_transform():
	var transf = Transform2D.IDENTITY
	transf = transf.translated(-position + vp_size() / 2)
	if zoom_type == ZoomType.CANVAS_SCALE:
		transf = transf.scaled(Vector2(zoom, zoom))
	vp.canvas_transform = transf

func _on_position_changed() -> void:
	_build_transform()

func _on_zoom_changed() -> void:
	if zoom_type == ZoomType.VIEWPORT_SIZE:
		vp.size_2d_override = vp.size / zoom
	else:
		vp.size_2d_override = vp.size
	_build_transform()

func mouse_world_position() -> Vector2:
	return vp.canvas_transform.affine_inverse() * vp.get_mouse_position()

func _mouse_pos_rel() -> Vector2:
	var m_world = mouse_world_position()
	var m_rel = m_world - position + vp_size() / 2
	return m_rel / Vector2(vp_size())

func _bound_zoom_params() -> float:
	var lt = area_bounds.position
	var rb = lt + area_bounds.size
	var min_dist_x = min( # minimum dist to outline of area bounds (x-dir)
		abs(lt.x - position.x),
		abs(rb.x - position.x),
	)
	var min_dist_y = min( # minimum dist to outline of area bounds (y-dir)
		abs(lt.y - position.y),
		abs(rb.y - position.y),
	)
	var min_zoom_xy = Vector2(vp.size) / (2 * Vector2(min_dist_x, min_dist_y))
	return max(min_zoom_xy.x, min_zoom_xy.y)

func mouse_zoom_in() -> void:
	var z = zoom * (1 + mouse_zoom_step)
	if z > zoom_max:
		return
	
	zoom = z
	var rel = _mouse_pos_rel() - Vector2(0.5, 0.5)
	position += rel * (vp_size() * mouse_zoom_step)

func mouse_zoom_out() -> void:
	var z = zoom / (1 + mouse_zoom_step)
	if z < zoom_min:
		return
	
	var rel = _mouse_pos_rel() - Vector2(0.5, 0.5)
	var npos = position - rel * (vp_size() * mouse_zoom_step)
	
	var view = _vp_rect_for_params(npos, z)
	if area_bounds.encloses(view) or !enable_area_bounds:
		position = npos
		zoom = z
	else:
		zoom = _bound_zoom_params()
