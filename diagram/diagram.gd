extends Node
class_name Diagram

@export var places: Array[Place]
@export var transitions: Array[Transition]
@export var arcs: Array[Arc]

@onready var place_scene = preload("res://diagram/place/place.tscn")
@onready var transition_scene = preload("res://diagram/transition/transition.tscn")
@onready var arc_scene = preload("res://diagram/arc/arc.tscn")

func _ready() -> void:
	pass

func clear():
	places.map(func(p: Place): p.queue_free())
	places.clear()
	
	transitions.map(func(t: Transition): t.queue_free())
	transitions.clear()
	
	arcs.map(func(a: Arc): a.queue_free())
	arcs.clear()

func serialize() -> String:
	var data = {
		"places": [],
		"transitions": [],
	}
	for place in places:
		data["places"].push_back(place.serialize())
	for transition in transitions:
		data["transitions"].push_back(transition.serialize())
	
	return JSON.stringify(data)

func deserialize(s: String) -> bool:
	clear()
	
	var data = JSON.parse_string(s)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Diagram JSON: parse failed or invalid data")
		return false
	
	var p_arr = data.get("places")
	if typeof(p_arr) != TYPE_ARRAY:
		push_error("Diagram JSON: places field missing or invalid")
		return false
	for p in p_arr:
		_deserialize_place(p)
	
	var t_arr = data.get("transitions")
	if typeof(t_arr) != TYPE_ARRAY:
		push_error("Diagram JSON: transitions field missing or invalid")
		return false
	for t in t_arr:
		_deserialize_transition(t)
	
	_dedup_place_ids()
	_dedup_transition_ids()
	
	return true

func _dedup_place_ids():
	var seen: Array[int] = []
	for place in places:
		if place.id in seen:
			place.id = _new_place_id()
		seen.push_back(place.id)

func _dedup_transition_ids():
	var seen: Array[int] = []
	for transition in transitions:
		if transition.id in seen:
			transition.id = _new_transition_id()
		seen.push_back(transition.id)

func _deserialize_place(d: Variant) -> bool:
	var place: Place = place_scene.instantiate()
	if not place.deserialize(d):
		place.queue_free()
		return false
	add_child(place)
	places.append(place)
	return true

func _deserialize_transition(d: Variant) -> bool:
	var transition: Transition = transition_scene.instantiate()
	if not transition.deserialize(d):
		transition.queue_free()
		return false
	add_child(transition)
	transitions.append(transition)
	return true

func get_interact_ctrl() -> InteractCtrl:
	return $InteractCtrl

func get_arc_connecting(start: Vertex, end: Vertex) -> Arc:
	return arcs.filter(func(a: Arc): return a.start == start and a.end == end).pop_front()

func connect_arc(start: Vertex, end: Vertex):
	if not could_connect_arc(start, end):
		return
	var arc: Arc = arc_scene.instantiate()
	arc.start = start
	arc.end = end
	add_child(arc)
	arcs.push_front(arc)

func could_connect_arc(start: Vertex, end: Vertex) -> bool:
	if start == null or end == null:
		return false
	if start == end:
		return false
	if get_arc_connecting(start, end) != null:
		return false
	if (start is Place and end is Place) or (start is Transition and end is Transition):
		return false
	return true

func get_place_under(pos: Vector2) -> Place:
	return places.filter(func(p: Place): return p.intersect_box(pos)).pop_front()

func get_transition_under(pos: Vector2) -> Transition:
	return transitions.filter(func(t: Transition): return t.intersect_box(pos)).pop_front()

func get_vertex_under(pos: Vector2) -> Vertex:
	var place = get_place_under(pos)
	if place != null:
		return place
	var transition = get_transition_under(pos)
	if transition != null:
		return transition
	return null

func get_arc_under(pos: Vector2) -> Arc:
	return arcs.filter(func(a: Arc): return a.intersect(pos)).pop_front()

func move_vertex(vertex: Vertex, pos: Vector2):
	vertex.position = pos

func delete_arc(arc: Arc):
	arcs = arcs.filter(func(a: Arc): return a != arc)
	arc.queue_free()

func delete_vertex(vertex: Vertex):
	var d = arcs.filter(func(a: Arc): return a.start == vertex or a.end == vertex)
	arcs = arcs.filter(func(a: Arc): return not (a in d))
	d.map(func(a: Arc): a.queue_free())
	
	places = places.filter(func(p: Place): return p != vertex)
	transitions = transitions.filter(func(t: Transition): return t != vertex)
	vertex.queue_free()

func spawn_place(pos: Vector2):
	var place: Place = place_scene.instantiate()
	place.id = _new_place_id()
	place.position = pos
	add_child(place)
	places.append(place)

func spawn_transition(pos: Vector2):
	var transition: Transition = transition_scene.instantiate()
	transition.id = _new_transition_id()
	transition.position = pos
	add_child(transition)
	transitions.append(transition)

func _new_place_id() -> int:
	var id = 1
	for place in places:
		if place.id >= id:
			id = place.id + 1
	return id

func _new_transition_id() -> int:
	var id = 1
	for transition in transitions:
		if transition.id >= id:
			id = transition.id + 1
	return id

func set_id(vertex: Vertex, id: int):
	if vertex is Place:
		_set_place_id(vertex, id)
	elif vertex is Transition:
		_set_transition_id(vertex, id)

func _set_place_id(place: Place, id: int):
	for other in places:
		if other.id == id:
			other.id = place.id
			break
	place.id = id

func _set_transition_id(transition: Transition, id: int):
	for other in transitions:
		if other.id == id:
			other.id = transition.id
			break
	transition.id = id
