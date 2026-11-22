extends Node
class_name InteractCtrl

enum InteractMode {SELECT, PUT_PLACE, CONNECT_ARC, GRAB_PLACE, GRAB_ARC}

@export var places: Array[Place]
@export var arcs: Array[Arc]
@export var camera: CameraCtrl

var mode: InteractMode
@onready var place_vis: Node2D = $PlaceVis
@onready var place_sel: Node2D = $PlaceSel
@onready var arc_sel: Node2D = $ArcSel
@onready var arc_vis: Node2D = $ArcVis

@onready var place_scene = preload("res://diagram/place/place.tscn")
@onready var arc_scene = preload("res://diagram/arc/arc.tscn")

var selected: Object = null

var drag_start: Vector2 = Vector2.INF
var dragged: Object = null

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
		dragged = null
		drag_start = Vector2.INF
		selected = null
		reset_selection_vis()
		reset_hovered()
	elif old == InteractMode.GRAB_PLACE:
		grabbed_place = null
	elif old == InteractMode.GRAB_ARC:
		grabbed_arc = null
	elif old == InteractMode.CONNECT_ARC:
		dragged = null
		arc_vis.visible = false
	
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
			elif mode == InteractMode.CONNECT_ARC:
				var mpos = camera.mouse_world_position()
				var p = get_place_under(mpos)
				if p != null:
					dragged = p
					arc_vis.visible = true
					arc_vis.start = dragged
					arc_vis.end_pos = mpos
			elif mode == InteractMode.SELECT:
				var mpos = camera.mouse_world_position()
				var h = get_object_under(mpos)
				if h != null:
					dragged = h
					drag_start = mpos
		elif !event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if mode == InteractMode.GRAB_PLACE:
				switch_mode(InteractMode.SELECT)
			elif mode == InteractMode.GRAB_ARC:
				switch_mode(InteractMode.SELECT)
			elif mode == InteractMode.SELECT:
				selected = dragged
				dragged = null
				drag_start = Vector2.INF
				
				reset_selection_vis()
				if selected is Place:
					place_sel.visible = true
					place_sel.position = selected.position
				elif selected is Arc:
					arc_sel.visible = true
					arc_sel.curve = selected.get_curve()
			elif mode == InteractMode.CONNECT_ARC:
				var mpos = camera.mouse_world_position()
				var end = get_place_under(mpos)
				if end != null:
					connect_arc(dragged, end)
				dragged = null
				arc_vis.visible = false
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
			if dragged != null and (mpos - drag_start).length_squared() > 10 ** 2:
				if dragged is Place:
					grabbed_place = dragged
					switch_mode(InteractMode.GRAB_PLACE)
					return
				elif dragged is Arc:
					grabbed_arc = dragged
					switch_mode(InteractMode.GRAB_ARC)
					return
			var h = get_object_under(mpos)
			for arc in arcs:
				arc.hovered = arc == h
			for place in places:
				place.hovered = place == h
		elif mode == InteractMode.GRAB_PLACE:
			move_place(grabbed_place, mpos)
		elif mode == InteractMode.GRAB_ARC:
			grabbed_arc.set_tween(mpos)
		elif mode == InteractMode.CONNECT_ARC:
			if dragged != null:
				arc_vis.end_pos = mpos
	elif event is InputEventKey:
		if mode == InteractMode.SELECT:
			if event.keycode == Key.KEY_BACKSPACE and event.pressed:
				if selected is Place:
					delete_place(selected)
				elif selected is Arc:
					delete_arc(selected)
				selected = null
				reset_selection_vis()
			elif event.keycode == Key.KEY_UP and event.pressed:
				if selected is Place:
					selected.markers += 1
				elif selected is Arc:
					selected.weight += 1
			elif event.keycode == Key.KEY_DOWN and event.pressed:
				if selected is Place:
					selected.markers -= 1
				elif selected is Arc:
					selected.weight -= 1
		if event.keycode == Key.KEY_E and event.pressed:
			switch_mode(InteractMode.PUT_PLACE)
		elif event.keycode == Key.KEY_W and event.pressed:
			switch_mode(InteractMode.CONNECT_ARC)
		elif event.keycode == Key.KEY_ESCAPE and event.pressed:
			switch_mode(InteractMode.SELECT)

func force_hover_update(): # HACK: update hover with synthetic motion event
	_input(InputEventMouseMotion.new())

func get_object_under(pos: Vector2) -> Object:
	var place = get_place_under(pos)
	if place != null:
		return place
	var arc = get_arc_under(pos)
	if arc != null:
		return arc
	return null

func get_arc_connecting(start: Place, end: Place) -> Arc:
	return arcs.filter(func(a: Arc): return a.start == start and a.end == end).pop_front()

func connect_arc(start: Place, end: Place):
	if start == end:
		return
	if get_arc_connecting(start, end) != null:
		return
	var arc: Arc = arc_scene.instantiate()
	arc.start = start
	arc.end = end
	add_sibling(arc)
	arcs.push_front(arc)

func reset_selection_vis():
	place_sel.visible = false
	arc_sel.visible = false

func reset_hovered():
	for arc in arcs:
		arc.hovered = false
	for place in places:
		place.hovered = false

func get_place_under(pos: Vector2) -> Place:
	return places.filter(func(p: Place): return p.intersect_box(pos)).pop_front()

func get_arc_under(pos: Vector2) -> Arc:
	return arcs.filter(func(a: Arc): return a.intersect(pos)).pop_front()

func move_place(place: Place, pos: Vector2):
	place.position = pos

func delete_arc(arc: Arc):
	arcs = arcs.filter(func(a: Arc): return a != arc)
	arc.queue_free()

func delete_place(place: Place):
	var d = arcs.filter(func(a: Arc): return a.start == place or a.end == place)
	arcs = arcs.filter(func(a: Arc): return not (a in d))
	d.map(func(a: Arc): a.queue_free())
	
	places = places.filter(func(p: Place): return p != place)
	place.queue_free()

func spawn_place():
	var place: Place = place_scene.instantiate()
	place.position = camera.mouse_world_position()
	add_sibling(place)
	places.push_front(place)
