extends AcceptDialog
class_name DropToOpenDialog

var root: Window

signal schematic_dropped

func _ready() -> void:
	# Signals that need to be registered on the main window
	root = get_parent().get_window()
	root.size_changed.connect(_on_root_resized)
	root.files_dropped.connect(_on_drop_file)
	root.window_input.connect(_on_input)
	
	# Signals for this dialog
	confirmed.connect(_on_close)
	window_input.connect(_on_input)
	
	_on_root_resized()

func _on_root_resized():
	size = root.size - Vector2i(100, 200)
	size = size.clamp(Vector2i.ZERO, Vector2i(900, 700))
	position = (root.size - size) * 0.5

func _on_drop_file(files: PackedStringArray):
	schematic_dropped.emit(files[0])
	_on_close()

func _on_close():
	queue_free()

func _on_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("ui_close_dialog"):
			_on_close()
