@tool
extends Vertex
class_name Transition

const SIZE: float = 2 * Place.RADIUS
const WIDTH: float = SIZE / 4

@onready var selection: TransitionSelection = $TransitionSelection
@onready var handle: TransitionHandle = $TransitionHandle

var live: bool = true:
	set(val):
		live = val
		queue_redraw()

var selected: bool = false:
	set(val):
		selected = val
		selection.visible = selected
		show_handle = selected

var show_handle: bool = false:
	set(val):
		show_handle = val
		handle.visible = show_handle

var handle_hovered: bool = false:
	set(val):
		handle_hovered = val
		handle.hovered = handle_hovered

# used during firing sequence as a countdown for amount of tokens gathered
# from or output into a place
var required_tokens: int = 0

func _ready() -> void:
	super._ready()

func _draw() -> void:
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	
	draw_rect(Rect2(-WIDTH/2, -SIZE/2, WIDTH, SIZE), color, true)
	
	if not live:
		_draw_hatching()

func _draw_hatching():
	const s = WIDTH # dist between lines
	const segs = int(SIZE / s)
	
	for i in range(segs):
		var y1 = i * s - SIZE / 2
		var y2 = (i + 1) * s - SIZE / 2
		var x1 = WIDTH / 2
		var x2 = -WIDTH / 2
		draw_line(Vector2(x1, y1), Vector2(x2, y2), Color.GRAY, 5)
	
	draw_rect(Rect2(-WIDTH/2, -SIZE/2, WIDTH, SIZE), Color.GRAY, false, 5)

func serialize() -> Dictionary:
	var data = {
		"id": id,
		"position": [
			position.x,
			position.y,
		],
		"rotation": rotation,
	}
	return data

func deserialize(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		# parse failed (returned null) or json invalid
		push_error("Transition JSON: failed to parse")
		return false
	
	var i = data.get("id")
	if typeof(i) != TYPE_FLOAT:
		push_error("Transition JSON: id field missing or invalid")
		return false
	i = int(i)
	if i < 1:
		push_error("Transition JSON: id field invalid")
		return false
	id = i
	
	var p = data.get("position")
	if typeof(p) != TYPE_ARRAY or p.size() != 2:
		push_error("Transition JSON: position field missing or invalid")
		return false
	if typeof(p[0]) != TYPE_FLOAT or typeof(p[1]) != TYPE_FLOAT:
		push_error("Transition JSON: position array invalid")
		return false
	position = Vector2(p[0], p[1])
	
	var r = data.get("rotation")
	if typeof(r) != TYPE_FLOAT:
		push_error("Transition JSON: rotation field missing or invalid")
		return false
	rotation = fmod(r, TAU)
	
	return true
