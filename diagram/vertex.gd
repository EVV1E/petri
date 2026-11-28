@abstract
extends Node2D
class_name Vertex

var last_pos: Vector2
var last_rot: float
var hovered: bool = false:
	set(val):
		hovered = val
		queue_redraw()
@export var id: int = 1:
	set(val):
		if val < 1:
			return
		id = val
		id_changed.emit()

signal moved
signal rotated
signal id_changed

func _ready() -> void:
	set_notify_local_transform(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
		if !position.is_equal_approx(last_pos):
			moved.emit()
			last_pos = position
		if !is_equal_approx(rotation, last_rot):
			rotated.emit()
			last_rot = rotation

func intersect_box(pos: Vector2) -> bool:
	var diff = position - pos
	return max(abs(diff.x), abs(diff.y)) < Place.BOX_RADIUS
