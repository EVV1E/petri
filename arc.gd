@tool
extends Path2D
class_name Arc

@export var start: Place:
	set(val):
		start = val
		_rebuild_curve()
@export var end: Place:
	set(val):
		end = val
		_rebuild_curve()

func _ready() -> void:
	start.moved.connect(_rebuild_curve)
	end.moved.connect(_rebuild_curve)
	$Tween.moved.connect(_rebuild_curve)
	_rebuild_curve()

func _process(delta: float) -> void:
	pass

func _rebuild_curve():
	var pos1: Vector2 = position # default is our own pos
	if start != null:
		pos1 = start.position
	var pos2: Vector2 = $Tween.position
	var pos3: Vector2 = pos1 + Vector2(100, 0) # default is 100px towards x
	if end != null:
		pos3 = end.position
	
	var diff = pos1 - pos3
	var ease = diff / 4
	
	#var diff1 = pos1 - pos2 # ease based on directions
	#var diff2 = pos2 - pos3
	#var ease = (diff1.normalized() + diff2.normalized()) / 2
	#ease *= (diff1.abs() + diff2.abs()) / 2
	
	curve = Curve2D.new()
	curve.add_point(pos1)
	curve.add_point(pos2, ease, -ease)
	curve.add_point(pos3)

func _draw() -> void:
	draw_polyline(curve.get_baked_points(), Color.GREEN, 5)
	_draw_arrow()

func _draw_arrow():
	const size = 20
	var props = curve.sample_baked_with_rotation(curve.get_baked_length() / 2)
	var pos = props.get_origin() - position
	var off = props.x * size
	var points = [ pos + off, pos + off.rotated(TAU / 3), pos + off.rotated(TAU / 3 * 2) ]
	var color = Color.GREEN
	draw_colored_polygon(points, color)
