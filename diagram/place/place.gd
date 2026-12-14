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
var selected: bool = false:
	set(val):
		selected = val
		selection.visible = selected

func _ready() -> void:
	super._ready()

func _draw() -> void:
	var font = ThemeDB.fallback_font
	const dot_radius = 35
	
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	
	draw_circle(Vector2(0, 0), RADIUS, Color.WHITE)
	draw_circle(Vector2(0, 0), RADIUS, color, false, 7)
	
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

func serialize() -> Dictionary:
	var data = {
		"id": id,
		"position": [
			position.x,
			position.y,
		],
		"tokens": initial_tokens,
	}
	return data

func deserialize(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		# parse failed (returned null) or json invalid
		push_error("Place JSON: failed to parse")
		return false
	
	var i = data.get("id")
	if typeof(i) != TYPE_FLOAT:
		push_error("Place JSON: id field missing or invalid")
		return false
	i = int(i)
	if i < 1:
		push_error("Place JSON: id field invalid")
		return false
	id = i
	
	var p = data.get("position")
	if typeof(p) != TYPE_ARRAY or p.size() != 2:
		push_error("Place JSON: position field missing or invalid")
		return false
	if typeof(p[0]) != TYPE_FLOAT or typeof(p[1]) != TYPE_FLOAT:
		push_error("Place JSON: position array invalid")
		return false
	position = Vector2(p[0], p[1])
	
	var t = data.get("tokens")
	if typeof(t) != TYPE_FLOAT:
		push_error("Place JSON: tokens field missing or invalid")
		return false
	t = int(t)
	if t < 0:
		push_error("Place JSON: tokens field invalid")
		return false
	initial_tokens = t
	
	return true

func intersect(pos: Vector2) -> bool:
	return (position - pos).length_squared() < RADIUS ** 2
