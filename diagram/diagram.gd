@tool
extends Node
class_name Diagram

@export var places: Array[Place]
@export var arcs: Array[Arc]

@onready var place_scene = preload("res://diagram/place/place.tscn")
@onready var arc_scene = preload("res://diagram/arc/arc.tscn")

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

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

func spawn_place(pos: Vector2):
	var place: Place = place_scene.instantiate()
	place.position = pos
	add_sibling(place)
	places.push_front(place)
