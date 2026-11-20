extends Node
class_name InteractCtrl

@export var places: Array[Place]
@onready var place_scene = preload("res://place.tscn")
@export var camera: CameraCtrl

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.mouse_zoom_in()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.mouse_zoom_out()
	if event is InputEventKey:
		if event.keycode == Key.KEY_E and event.pressed:
			var place: Place = place_scene.instantiate()
			place.position = camera.mouse_world_position()
			place.markers = randi() % 10
			add_child(place)
			places.push_back(place)
