@tool
extends Node2D
class_name VertexLabel

@onready var parent: Vertex = get_parent()
@export var offset: Vector2 = Vector2(0, -Place.RADIUS - 25):
	set(val):
		offset = val
		queue_redraw()

func _ready() -> void:
	parent.rotated.connect(func(): queue_redraw())
	parent.id_changed.connect(func(): queue_redraw())

func _draw():
	if parent == null:
		return
	
	var prefix = ""
	if parent is Place:
		prefix = "p"
	elif parent is Transition:
		prefix = "t"
	
	draw_set_transform(Vector2.ZERO, -parent.rotation)
	
	const color = Color(0.21, 0.21, 0.21)
	const size = 40
	var font = ThemeDB.fallback_font
	var label = prefix + str(parent.id)
	
	var s = font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
	var pos = Vector2(-s.x / 2, -font.get_height(size) / 2 + font.get_ascent(size))
	pos += offset
	draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, -1, size, color)
