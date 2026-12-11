extends Node
class_name SimulationCtrl

@onready var diagram: Diagram = get_parent()
var firing: Transition = null

signal started_firing
signal finished_firing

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
	firing = null

func fire(transition: Transition):
	if firing != null:
		return
	if not is_live(transition):
		return
	firing = transition
	started_firing.emit()
	
	var incoming = arcs_into(transition)
	if incoming.size() == 0:
		_fire_output_tokens(false)
		return
	
	firing.required_tokens = 0
	for arc in incoming:
		firing.required_tokens += arc.weight
		
		var place_in = arc.start as Place
		for i in range(arc.weight):
			var token = arc.add_token(i * Token.RADIUS * 3)
			token.started.connect(func(): place_in.tokens -= 1)
			token.arrived.connect(_token_in_transition)

func _token_in_transition():
	firing.required_tokens -= 1
	if firing.required_tokens > 0:
		# more tokens need to arrive first
		return
	_fire_output_tokens(true)

func _fire_output_tokens(delay: bool):
	firing.required_tokens = 0
	
	var outgoing = arcs_out_of(firing)
	if outgoing.size() == 0:
		_finish_firing()
		return
	
	if delay:
		await get_tree().create_timer(0.25).timeout
	
	for arc in outgoing:
		firing.required_tokens += arc.weight
		
		var place_out = arc.end as Place
		for i in range(arc.weight):
			var token = arc.add_token(i * Token.RADIUS * 3)
			token.arrived.connect(_token_in_place.bind(place_out))

func _token_in_place(place: Place):
	place.tokens += 1
	firing.required_tokens -= 1
	if firing.required_tokens > 0:
		# more tokens need to arrive first
		return
	_finish_firing()

func _finish_firing():
	firing = null
	for transition in diagram.transitions:
		_update_live(transition)
	finished_firing.emit()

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
	return diagram.arcs.filter(func(a: Arc): return a.end == transition)

func arcs_out_of(transition: Transition) -> Array[Arc]:
	return diagram.arcs.filter(func(a: Arc): return a.start == transition)
