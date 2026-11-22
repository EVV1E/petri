@tool
extends Node2D
class_name Arc

@onready var path: Path2D = $Path

@export var start: Place:
	set(val):
		start = val
		if start != null and !start.moved.is_connected(rebuild_curve):
			start.moved.connect(rebuild_curve)
		rebuild_curve()
@export var end: Place:
	set(val):
		end = val
		if end != null and !end.moved.is_connected(rebuild_curve):
			end.moved.connect(rebuild_curve)
		rebuild_curve()
var tween: ArcTween = null
var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()

func _ready() -> void:
	rebuild_curve()

func _process(delta: float) -> void:
	pass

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
	var ease = diff / 4
	
	#var diff1 = pos1 - pos2 # ease based on directions
	#var diff2 = pos2 - pos3
	#var ease = (diff1.normalized() + diff2.normalized()) / 2
	#ease *= (diff1.abs() + diff2.abs()) / 2
	
	var curve = Curve2D.new()
	curve.add_point(pos1)
	curve.add_point(pos2, ease, -ease)
	curve.add_point(pos3)
	path.curve = curve
	
	queue_redraw()

func _draw() -> void:
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	var points: PackedVector2Array = path.curve.get_baked_points()
	draw_polyline(points, color, 5)
	_draw_arrow(color)

func _draw_arrow(color: Color):
	const size = 20
	var curve = path.curve
	var props = curve.sample_baked_with_rotation(curve.get_baked_length() / 2)
	var pos = props.get_origin()
	var off = props.x * size
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	draw_colored_polygon(points, color)

func intersect(pos: Vector2) -> bool:
	return (path.curve.get_closest_point(pos) - pos).length_squared() < 40 ** 2
