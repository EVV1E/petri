extends SubViewport
class_name DiagramViewport

signal mouse_exited

@onready var diagram = $Diagram
@onready var drop_dest_scene = preload("res://ui/drop_to_open.tscn")

@export var open_file_dialog: FileDialog
@export var save_file_dialog: FileDialog

func _ready():
	pass

func _notification(what: int):
	if what == NOTIFICATION_VP_MOUSE_EXIT:
		mouse_exited.emit()

func _on_open_pressed():
	if OS.has_feature("web"):
		# For web, open drag-and-drop file open dialog
		open_drop_dialog()
	else:
		# Otherwise, use native file chooser dialog
		open_file_dialog.popup_file_dialog()

func open_drop_dialog():
	var popup: DropToOpenDialog = drop_dest_scene.instantiate()
	popup.schematic_dropped.connect(_do_open_schematic)
	get_tree().root.add_child(popup)

func _do_open_schematic(path: String):
	var file = FileAccess.open(path, FileAccess.READ)
	var data = file.get_as_text()
	file.close()
	
	var ndiagram = Petri.restart()
	ndiagram.ready.connect(func(): ndiagram.deserialize(data))

func _on_save_pressed():
	if OS.has_feature("web"):
		# For web, download schematic
		_do_download_schematic()
	else:
		# Otherwise, use native file chooser dialog
		save_file_dialog.popup_file_dialog()

func _do_save_schematic(path: String):
	var data = diagram.serialize()
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(data)
	file.close()

func _do_download_schematic():
	var data: String = diagram.serialize()
	JavaScriptBridge.download_buffer(data.to_utf8_buffer(), "schematic.json", "application/json")
