@tool

extends Node2D
class_name Place

const RADIUS: float = 64
@export_range(0, 99, 1, "or_greater") var markers: int = 0:
	set(val):
		markers = val
		queue_redraw()
var size_mod: float = 1
var last_pos: Vector2

var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()

signal moved

func _ready() -> void:
	set_notify_transform(true)

func _process(delta: float) -> void:
	#size_mod = 1 + 0.05 * sin(Time.get_ticks_msec() / 400.0)
	#queue_redraw()
	pass

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		if !position.is_equal_approx(last_pos):
			moved.emit()
			last_pos = position

func _draw() -> void:
	var font = ThemeDB.fallback_font
	const dot_radius = 35
	
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.3)
		_draw_box()
	
	draw_circle(Vector2(0, 0), RADIUS * size_mod, Color.WHITE)
	draw_circle(Vector2(0, 0), RADIUS * size_mod, color, false, 7, true)
	
	if markers == 1:
		_draw_token(Vector2(0, 0))
	elif markers < 4:
		var angle = TAU / markers
		for i in range(markers):
			_draw_token(Vector2(dot_radius, 0).rotated(i * angle))
	elif markers == 4:
		for i in range(4):
			_draw_token(Vector2(dot_radius, 0).rotated(i * PI / 2 + PI / 4))
	else:
		const size = 80
		var text = "%d" % markers
		var s = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
		draw_string(font, Vector2(-s.x/2, s.y/4), text, HORIZONTAL_ALIGNMENT_CENTER, -1, size, Color.BLACK)

func _draw_box():
	const w: float = 5
	const r = RADIUS * 1.25
	draw_dashed_line(Vector2(-r - w/2, -r), Vector2( r + w/2, -r), Color.DIM_GRAY, w, 30)
	draw_dashed_line(Vector2(-r - w/2,  r), Vector2( r + w/2,  r), Color.DIM_GRAY, w, 30)
	draw_dashed_line(Vector2(-r, -r - w/2), Vector2(-r,  r + w/2), Color.DIM_GRAY, w, 30)
	draw_dashed_line(Vector2( r, -r - w/2), Vector2( r,  r + w/2), Color.DIM_GRAY, w, 30)

func _draw_token(place: Vector2):
	const dot_size = 10
	draw_circle(place, dot_size, Color.BLACK, true, -1, false)

func intersect(pos: Vector2) -> bool:
	return (position - pos).length_squared() < RADIUS ** 2
