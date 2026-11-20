@tool

extends Node2D
class_name Place

const RADIUS: float = 64
@export_range(0, 99, 1, "or_greater") var markers: int = 0:
	set(val):
		markers = val
		queue_redraw()
var size_mod: float = 1

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	#size_mod = 1 + 0.05 * sin(Time.get_ticks_msec() / 400.0)
	#queue_redraw()
	pass

func _draw() -> void:
	var font = ThemeDB.fallback_font
	const dot_size = 10
	const dot_radius = 35
	
	draw_circle(Vector2(0, 0), RADIUS * size_mod, Color.GREEN, false, 7, true)
	
	if markers == 1:
		draw_circle(Vector2(0, 0), dot_size, Color.BLACK)
	elif markers < 4:
		var angle = TAU / markers
		for i in range(markers):
			draw_circle(Vector2(dot_radius, 0).rotated(i * angle), dot_size, Color.BLACK)
	elif markers == 4:
		for i in range(4):
			draw_circle(Vector2(dot_radius, 0).rotated(i * PI / 2 + PI / 4), dot_size, Color.BLACK)
	else:
		const size = 80
		var text = "%d" % markers
		var s = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
		draw_string(font, Vector2(-s.x/2, s.y/4), text, HORIZONTAL_ALIGNMENT_CENTER, -1, size, Color.BLACK)
