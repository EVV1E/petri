@tool
extends Vertex
class_name Transition

const SIZE: float = 2 * Place.RADIUS
const WIDTH: float = SIZE / 4

var live: bool = true:
	set(val):
		live = val
		queue_redraw()

# used during firing sequence as a countdown for amount of tokens gathered
# from or output into a place
var required_tokens: int = 0

func _ready() -> void:
	super._ready()

func _process(delta: float) -> void:
	pass

func _draw() -> void:
	var color = Color.GREEN
	if hovered:
		color = color.lightened(0.55)
	
	draw_rect(Rect2(-WIDTH/2, -SIZE/2, WIDTH, SIZE), color, true)
	
	if not live:
		_draw_hatching()
	
	_draw_label()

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
