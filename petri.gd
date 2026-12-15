extends Node

func _ready() -> void:
	var window = get_tree().root
	window.dpi_changed.connect(_dpi_changed)

func _dpi_changed():
	var scale = DisplayServer.screen_get_scale(DisplayServer.SCREEN_OF_MAIN_WINDOW)
	var window = get_tree().root
	window.content_scale_factor = scale

# Restart Main Scene and return newly created about-to-be-current Diagram
func restart() -> Diagram:
	var res: PackedScene = load("res://main.tscn")
	var new = res.instantiate()
	get_tree().call_deferred("change_scene_to_node", new)
	
	return new.find_child("Diagram")
