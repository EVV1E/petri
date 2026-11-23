@tool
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

func _process(delta: float) -> void:
	pass

func get_arc_connecting(start: Vertex, end: Vertex) -> Arc:
	return arcs.filter(func(a: Arc): return a.start == start and a.end == end).pop_front()

func connect_arc(start: Vertex, end: Vertex):
	if start == end:
		return
	if get_arc_connecting(start, end) != null:
		return
	if (start is Place and end is Place) or (start is Transition and end is Transition):
		return
	var arc: Arc = arc_scene.instantiate()
	arc.start = start
	arc.end = end
	add_sibling(arc)
	arcs.push_front(arc)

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
	place.position = pos
	add_sibling(place)
	places.push_front(place)

func spawn_transition(pos: Vector2):
	var transition: Transition = transition_scene.instantiate()
	transition.position = pos
	add_sibling(transition)
	transitions.push_front(transition)
