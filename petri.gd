extends Node

func _ready() -> void:
	pass

# Restart Main Scene and return newly created about-to-be-current Diagram
func restart() -> Diagram:
	var res: PackedScene = load("res://main.tscn")
	var new = res.instantiate()
	get_tree().call_deferred("change_scene_to_node", new)
	
	return new.find_child("Diagram")
