extends Node
class_name SimulationCtrl

@onready var diagram: Diagram = get_parent()

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func start():
	for transition in diagram.transitions:
		_update_live(transition)

func reset():
	for place in diagram.places:
		place.tokens = place.initial_tokens
	for transition in diagram.transitions:
		transition.live = true
	for arc in diagram.arcs:
		arc.show_placeholder = false
		arc.remove_tokens()

func _update_live(transition: Transition):
	transition.live = is_live(transition)
	var incoming = arcs_into(transition)
	for arc in incoming:
		arc.show_placeholder = (arc.start as Place).tokens < arc.weight

func is_live(transition: Transition) -> bool:
	var incoming = arcs_into(transition)
	for arc in incoming:
		if (arc.start as Place).tokens < arc.weight:
			return false
	return true

func arcs_into(transition: Transition) -> Array[Arc]:
	var array: Array[Arc]
	for arc in diagram.arcs:
		if arc.end == transition:
			array.append(arc)
	return array
