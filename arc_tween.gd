@tool
extends Node2D
class_name ArcTween

var last_pos: Vector2

func _ready() -> void:
	set_notify_transform(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		if !position.is_equal_approx(last_pos):
			var parent = get_parent()
			if parent is Arc:
				parent.rebuild_curve()
			last_pos = position
	elif what == NOTIFICATION_ENTER_TREE:
		var parent = get_parent()
		if parent is Arc and parent.tween == null:
			parent.tween = self
			parent.rebuild_curve()
	elif what == NOTIFICATION_EXIT_TREE:
		var parent = get_parent()
		if parent is Arc and parent.tween == self:
			parent.tween = null
			parent.rebuild_curve()
