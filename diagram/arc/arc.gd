@tool
extends Node2D
class_name Arc

@onready var path: Path2D = $Path
@onready var token_scene = preload("res://diagram/arc/token/token.tscn")
@onready var selection_vis: ArcSelection = $ArcSelection

@export var start: Vertex:
	set(val):
		start = val
		if start != null and !start.moved.is_connected(rebuild_curve):
			start.moved.connect(rebuild_curve)
		rebuild_curve()
@export var end: Vertex:
	set(val):
		end = val
		if end != null and !end.moved.is_connected(rebuild_curve):
			end.moved.connect(rebuild_curve)
		rebuild_curve()
@export_range(1, 99, 1, "or_greater") var weight: int = 1:
	set(val):
		if val < 1:
			return
		weight = val
		queue_redraw()
var tween: ArcTween = null
var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()
var selected: bool = false:
	set(val):
		selected = val
		selection_vis.visible = selected
var show_placeholder: bool = false:
	set(val):
		show_placeholder = val
		queue_redraw()
var token_speed: float = 400

signal curve_updated

func _ready() -> void:
	rebuild_curve()

func _process(delta: float) -> void:
	var tokens = get_tokens()
	for token in tokens:
		if token.move(delta, token_speed):
			path.remove_child(token)
			token.queue_free()

func get_curve():
	return path.curve

func set_tween(pos: Vector2):
	if tween == null:
		tween = ArcTween.new()
		tween.set_script("res://diagram/arc/arc_tween.gd")
		add_child(tween)
	tween.position = pos
	rebuild_curve()

func remove_tween():
	if tween == null:
		return
	tween.queue_free()
	tween = null
	rebuild_curve()

func rebuild_curve():
	if path == null:
		return
	
	var pos1: Vector2 = position # default is our own pos
	if start != null:
		pos1 = start.position
	var pos3: Vector2 = pos1 + Vector2(100, 0) # default is 100px towards x
	if end != null:
		pos3 = end.position
	
	var pos2: Vector2 = lerp(pos1, pos3, 0.5)
	if tween != null:
		pos2 = tween.position
	
	var diff = pos1 - pos3
	var e = diff / 4
	
	#var diff1 = pos1 - pos2 # ease based on directions
	#var diff2 = pos2 - pos3
	#var e = (diff1.normalized() + diff2.normalized()) / 2
	#e *= (diff1.abs() + diff2.abs()) / 2
	
	var curve = Curve2D.new()
	curve.add_point(pos1)
	curve.add_point(pos2, e, -e)
	curve.add_point(pos3)
	path.curve = curve
	
	curve_updated.emit(curve)
	
	queue_redraw()

func get_tokens() -> Array[Token]:
	return path.get_children().filter(func(c): return c is Token)

func add_token(delay: float = 0.0) -> Token:
	var token: Token = token_scene.instantiate()
	token.delay = delay
	path.add_child(token)
	return token

func remove_tokens():
	var tokens = get_tokens()
	for token in tokens:
		path.remove_child(token)
		token.queue_free()

func _draw() -> void:
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	var points: PackedVector2Array = path.curve.get_baked_points()
	draw_polyline(points, color, 5)
	_draw_arrow(color)
	if weight > 1:
		_draw_weight(color)
	if show_placeholder:
		_draw_placeholder()

func _draw_arrow(color: Color):
	const size = 20
	var curve = path.curve
	var props = curve.sample_baked_with_rotation(curve.get_baked_length() / 2)
	var pos = props.get_origin()
	var off = props.x * size
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	draw_colored_polygon(points, color)

func _draw_weight(color: Color):
	const size = 35
	var font = ThemeDB.fallback_font
	var curve = get_curve()
	var sample_pos = curve.get_baked_length() - Place.RADIUS * 1.5
	var param = curve.sample_baked_with_rotation(sample_pos)
	var text = "(" + str(weight) + ")"
	var s = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
	var pos = param.origin + Vector2(-s.x / 2, -font.get_height(size) / 2 + font.get_ascent(size))
	pos += param.y * (max(s.x, s.y) / 2 + 4)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, -1, size, color)

func _draw_placeholder():
	var curve = get_curve()
	var sample_pos = curve.get_baked_length() - Token.RADIUS * 5
	var pos = curve.sample_baked(sample_pos)
	
	var r = Token.RADIUS + 6
	var segs = 15
	var a = TAU / segs
	var p = 0.5
	
	for i in range(segs):
		draw_arc(pos, r, i * a, (i + p) * a, 10, Color.GRAY, 4)

func intersect(pos: Vector2) -> bool:
	return (path.curve.get_closest_point(pos) - pos).length_squared() < 40 ** 2
