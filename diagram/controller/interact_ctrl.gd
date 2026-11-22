extends Node
class_name InteractCtrl

enum InteractMode {SELECT, PUT_PLACE, GRAB_PLACE, GRAB_ARC}

@export var places: Array[Place]
@export var arcs: Array[Arc]
@export var camera: CameraCtrl

var mode: InteractMode
@onready var place_vis: Node2D = $PlaceVis
@onready var place_sel: Node2D = $PlaceSel
@onready var arc_sel: Node2D = $ArcSel
@onready var place_scene = preload("res://diagram/place/place.tscn")

var grabbed_place: Place = null
var grabbed_arc: Arc = null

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
		arc_sel.visible = false
	elif old == InteractMode.GRAB_PLACE:
		grabbed_place = null
	elif old == InteractMode.GRAB_ARC:
		grabbed_arc = null
	
	if mode == InteractMode.PUT_PLACE:
		place_vis.position = camera.mouse_world_position()
		place_vis.visible = true
	
	force_hover_update()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.mouse_zoom_in()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.mouse_zoom_out()
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if mode == InteractMode.PUT_PLACE:
				spawn_place()
			elif mode == InteractMode.SELECT:
				var mpos = camera.mouse_world_position()
				var place = get_place_under(mpos)
				var arc = get_arc_under(mpos)
				if place != null:
					grabbed_place = place
					switch_mode(InteractMode.GRAB_PLACE)
				elif arc != null:
					grabbed_arc = arc
					switch_mode(InteractMode.GRAB_ARC)
		elif !event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if mode == InteractMode.GRAB_PLACE:
				switch_mode(InteractMode.SELECT)
			elif mode == InteractMode.GRAB_ARC:
				switch_mode(InteractMode.SELECT)
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			if mode == InteractMode.SELECT:
				var mpos = camera.mouse_world_position()
				var arc = get_arc_under(mpos)
				if arc != null:
					arc.remove_tween()
					force_hover_update()
	elif event is InputEventMouseMotion:
		var mpos = camera.mouse_world_position()
		if mode == InteractMode.PUT_PLACE:
			place_vis.position = mpos
		elif mode == InteractMode.SELECT:
			var place = get_place_under(mpos)
			var arc = get_arc_under(mpos)
			if place != null:
				place_sel.visible = true
				place_sel.position = place.position
			else:
				place_sel.visible = false
			
			if place == null and arc != null:
				arc_sel.visible = true
				arc_sel.curve = arc.get_curve()
			else:
				arc_sel.visible = false
		elif mode == InteractMode.GRAB_PLACE:
			move_place(grabbed_place, mpos)
		elif mode == InteractMode.GRAB_ARC:
			grabbed_arc.set_tween(mpos)
	elif event is InputEventKey:
		if event.keycode == Key.KEY_E and event.pressed:
			switch_mode(InteractMode.PUT_PLACE)
		elif event.keycode == Key.KEY_ESCAPE and event.pressed:
			switch_mode(InteractMode.SELECT)

func force_hover_update(): # HACK: update hover with synthetic motion event
	_input(InputEventMouseMotion.new())

func get_place_under(pos: Vector2) -> Place:
	return places.filter(func(p: Place): return p.intersect_box(pos)).pop_front()

func get_arc_under(pos: Vector2) -> Arc:
	return arcs.filter(func(a: Arc): return a.intersect(pos)).pop_front()

func move_place(place: Place, pos: Vector2):
	place.position = pos

func spawn_place():
	var place: Place = place_scene.instantiate()
	place.position = camera.mouse_world_position()
	place.markers = randi() % 10
	add_child(place)
	places.push_front(place)
