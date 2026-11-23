@abstract
extends Node2D
class_name Vertex

var last_pos: Vector2
var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()
@export var label: String = "V":
	set(val):
		label = val
		queue_redraw()

signal moved

func _ready() -> void:
	set_notify_local_transform(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		if !position.is_equal_approx(last_pos):
			moved.emit()
			last_pos = position

func _draw_label():
	const color = Color(0.21, 0.21, 0.21)
	const size = 40
	var font = ThemeDB.fallback_font
	var s = font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, size)
	var pos = Vector2(-s.x / 2, -Place.RADIUS - font.get_height(size) / 4)
	draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, -1, size, color)

func intersect_box(pos: Vector2) -> bool:
	var diff = position - pos
	return max(abs(diff.x), abs(diff.y)) < Place.BOX_RADIUS
