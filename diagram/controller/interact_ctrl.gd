extends Node
class_name InteractCtrl

enum InteractMode {SELECT, PUT_PLACE}

@export var places: Array[Place]
@export var arcs: Array[Arc]
@export var camera: CameraCtrl

var mode: InteractMode
@onready var place_vis: Node2D = $PlaceVis
@onready var place_sel: Node2D = $PlaceSel
@onready var place_scene = preload("res://diagram/place/place.tscn")

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func switch_mode(n: InteractMode):
	if n == mode:
		return
	var old = mode
	mode = n
	
	if old == InteractMode.PUT_PLACE:
		place_vis.visible = false
	elif old == InteractMode.SELECT:
		place_sel.visible = false
	
	if mode == InteractMode.PUT_PLACE:
		place_vis.position = camera.mouse_world_position()
		place_vis.visible = true
	
	_input(InputEventMouseMotion.new()) # HACK: update hover

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.mouse_zoom_in()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.mouse_zoom_out()
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if mode == InteractMode.PUT_PLACE:
				spawn_place()
	elif event is InputEventMouseMotion:
		var mpos = camera.mouse_world_position()
		if mode == InteractMode.PUT_PLACE:
			place_vis.position = mpos
		if mode == InteractMode.SELECT:
			var h = get_place_under(mpos)
			if h != null:
				place_sel.visible = true
				place_sel.position = h.position
			else:
				place_sel.visible = false
	elif event is InputEventKey:
		if event.keycode == Key.KEY_E and event.pressed:
			switch_mode(InteractMode.PUT_PLACE)
		elif event.keycode == Key.KEY_ESCAPE and event.pressed:
			switch_mode(InteractMode.SELECT)

func get_place_under(pos: Vector2) -> Place:
	return places.filter(func(p: Place): return p.intersect_box(pos)).pop_front()

func spawn_place():
	var place: Place = place_scene.instantiate()
	place.position = camera.mouse_world_position()
	place.markers = randi() % 10
	add_child(place)
	places.push_front(place)
