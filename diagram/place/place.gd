@tool
extends Vertex
class_name Place

const RADIUS: float = 64
const BOX_RADIUS: float = RADIUS * 1.25

@onready var selection: PlaceSelection = $PlaceSelection

@export_range(0, 99, 1, "or_greater") var initial_tokens: int = 0:
	set(val):
		if val < 0:
			return
		initial_tokens = val
		tokens = initial_tokens
var tokens: int = 0:
	set(val):
		if val < 0:
			return
		tokens = val
		queue_redraw()
var size_mod: float = 1
var selected: bool = false:
	set(val):
		selected = val
		selection.visible = selected

func _ready() -> void:
	super._ready()

func _process(delta: float) -> void:
	#size_mod = 1 + 0.05 * sin(Time.get_ticks_msec() / 400.0)
	#queue_redraw()
	pass

func _draw() -> void:
	var font = ThemeDB.fallback_font
	const dot_radius = 35
	
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	
	draw_circle(Vector2(0, 0), RADIUS * size_mod, Color.WHITE)
	draw_circle(Vector2(0, 0), RADIUS * size_mod, color, false, 7)
	
	if tokens == 1:
		_draw_token(Vector2(0, 0))
	elif tokens < 4:
		var angle = TAU / tokens
		for i in range(tokens):
			_draw_token(Vector2(dot_radius, 0).rotated(i * angle))
	elif tokens == 4:
		const r = dot_radius / sqrt(2)
		_draw_token(Vector2( r,  r))
		_draw_token(Vector2( r, -r))
		_draw_token(Vector2(-r, -r))
		_draw_token(Vector2(-r,  r))
	else:
		const size = 80
		var text = str(tokens)
		var s = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
		draw_string(font, Vector2(-s.x/2, s.y/4), text, HORIZONTAL_ALIGNMENT_CENTER, -1, size, Color.BLACK)

func _draw_token(place: Vector2):
	const dot_size = 15
	draw_circle(place, dot_size, Color.BLACK, true, -1, false)

func intersect(pos: Vector2) -> bool:
	return (position - pos).length_squared() < RADIUS ** 2
