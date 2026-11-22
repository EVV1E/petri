@tool
extends Node2D
class_name Place

const RADIUS: float = 64
const BOX_RADIUS: float = RADIUS * 1.25
@export_range(0, 99, 1, "or_greater") var markers: int = 0:
	set(val):
		if val < 0:
			return
		markers = val
		queue_redraw()
var size_mod: float = 1
var last_pos: Vector2
var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()
@export var label: String = "P":
	set(val):
		label = val
		queue_redraw()

signal moved

func _ready() -> void:
	set_notify_local_transform(true)

func _process(delta: float) -> void:
	#size_mod = 1 + 0.05 * sin(Time.get_ticks_msec() / 400.0)
	#queue_redraw()
	pass

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		if !position.is_equal_approx(last_pos):
			moved.emit()
			last_pos = position

func _draw() -> void:
	var font = ThemeDB.fallback_font
	const dot_radius = 40
	
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	
	draw_circle(Vector2(0, 0), RADIUS * size_mod, Color.WHITE)
	draw_circle(Vector2(0, 0), RADIUS * size_mod, color, false, 7)
	_draw_label()
	
	if markers == 1:
		_draw_token(Vector2(0, 0))
	elif markers < 4:
		var angle = TAU / markers
		for i in range(markers):
			_draw_token(Vector2(dot_radius, 0).rotated(i * angle))
	elif markers == 4:
		const r = dot_radius / sqrt(2)
		_draw_token(Vector2( r,  r))
		_draw_token(Vector2( r, -r))
		_draw_token(Vector2(-r, -r))
		_draw_token(Vector2(-r,  r))
	else:
		const size = 80
		var text = "%d" % markers
		var s = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
		draw_string(font, Vector2(-s.x/2, s.y/4), text, HORIZONTAL_ALIGNMENT_CENTER, -1, size, Color.BLACK)

func _draw_label():
	const color = Color(0.21, 0.21, 0.21)
	const size = 40
	var font = ThemeDB.fallback_font
	var s = font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
	var pos = Vector2(-s.x / 2, -RADIUS - font.get_height(size) / 4)
	draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, -1, size, color)

func _draw_token(place: Vector2):
	const dot_size = 10
	draw_circle(place, dot_size, Color.BLACK, true, -1, false)

func intersect_box(pos: Vector2) -> bool:
	var diff = position - pos
	return max(abs(diff.x), abs(diff.y)) < BOX_RADIUS

func intersect(pos: Vector2) -> bool:
	return (position - pos).length_squared() < RADIUS ** 2
