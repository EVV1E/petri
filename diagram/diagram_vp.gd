extends SubViewport
class_name DiagramViewport

signal mouse_exited

@onready var diagram = $Diagram

@export var open_file_dialog: FileDialog
@export var save_file_dialog: FileDialog

func _ready():
	pass

func _notification(what: int):
	if what == NOTIFICATION_VP_MOUSE_EXIT:
		mouse_exited.emit()

func _on_open_pressed():
	open_file_dialog.popup_file_dialog()

func _do_open_schematic(path: String):
	var file = FileAccess.open(path, FileAccess.READ)
	var data = file.get_as_text()
	file.close()
	
	var ndiagram = Petri.restart()
	ndiagram.ready.connect(func(): ndiagram.deserialize(data))

func _on_save_pressed():
	save_file_dialog.popup_file_dialog()

func _do_save_schematic(path: String):
	var data = diagram.serialize()
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(data)
	file.close()
