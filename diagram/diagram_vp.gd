extends SubViewport
class_name DiagramViewport

signal mouse_exited

func _ready():
	pass

func _notification(what: int):
	if what == NOTIFICATION_VP_MOUSE_EXIT:
		mouse_exited.emit()
