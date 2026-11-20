@tool
extends Node2D
class_name ArcTween

signal moved
var last_pos: Vector2

func _ready() -> void:
	set_notify_transform(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		if !position.is_equal_approx(last_pos):
			moved.emit()
			last_pos = position
