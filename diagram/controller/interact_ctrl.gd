extends Node
class_name InteractCtrl

enum InteractMode {
	SELECT,
	RUN,
	PUT_PLACE,
	PUT_TRANSITION,
	CONNECT_ARC,
	GRAB_VERTEX,
	GRAB_ARC,
	ROTATE_TRANSITION,
}

@onready var diagram: Diagram = get_parent()
@export var camera: CameraCtrl
@export var simulation: SimulationCtrl

var mode: InteractMode
@onready var place_vis: Node2D = $PlaceVis
@onready var place_sel: Node2D = $PlaceSel
@onready var arc_sel: Node2D = $ArcSel
@onready var arc_vis: Node2D = $ArcVis
@onready var transition_vis: Node2D = $TransitionVis
@onready var transition_sel: Node2D = $TransitionSel

var selected: Object = null

var drag_start_world: Vector2 = Vector2.INF
var drag_start: Vector2 = Vector2.INF # mouse location when starting drag (vp coords, not world)
var dragged: Object = null

var initial_rotation: float = 0

var grabbed_vertex: Vertex = null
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
	elif old == InteractMode.PUT_TRANSITION:
		transition_vis.visible = false
	elif old == InteractMode.SELECT:
		dragged = null
		drag_start_world = Vector2.INF
		drag_start = Vector2.INF
		selected = null
		reset_selection_vis()
		reset_hovered()
	elif old == InteractMode.GRAB_VERTEX:
		grabbed_vertex = null
	elif old == InteractMode.GRAB_ARC:
		grabbed_arc = null
	elif old == InteractMode.CONNECT_ARC:
		dragged = null
		arc_vis.visible = false
		Input.set_default_cursor_shape()
	elif old == InteractMode.ROTATE_TRANSITION:
		grabbed_vertex = null
		transition_sel.visible = false
		transition_sel.draw_outline = true
	elif old == InteractMode.RUN:
		simulation.reset()
	
	if mode == InteractMode.RUN:
		simulation.start()
	elif mode == InteractMode.PUT_PLACE:
		place_vis.position = camera.mouse_world_position()
		place_vis.visible = true
	elif mode == InteractMode.PUT_TRANSITION:
		transition_vis.position = camera.mouse_world_position()
		transition_vis.visible = true
	elif mode == InteractMode.ROTATE_TRANSITION:
		transition_sel.position = grabbed_vertex.position
		transition_sel.visible = true
		transition_sel.draw_outline = false
		transition_sel.rotate_handle_hovered = true
	elif mode == InteractMode.CONNECT_ARC:
		Input.set_default_cursor_shape(Input.CursorShape.CURSOR_CROSS)
	
	force_hover_update()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.mouse_zoom_in()
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.mouse_zoom_out()
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if mode == InteractMode.PUT_PLACE:
				diagram.spawn_place(camera.mouse_world_position())
			elif mode == InteractMode.PUT_TRANSITION:
				diagram.spawn_transition(camera.mouse_world_position())
			elif mode == InteractMode.CONNECT_ARC:
				var mpos = camera.mouse_world_position()
				dragged = diagram.get_vertex_under(mpos)
				arc_vis.visible = true
				arc_vis.start_pos = mpos
				arc_vis.end_pos = mpos
				
				if dragged != null:
					arc_vis.start_pos = dragged.position
			elif mode == InteractMode.SELECT:
				var mpos = camera.mouse_world_position()
				var h = get_object_under(mpos)
				if h != null:
					dragged = h
					drag_start = mouse_pos_vp()
					drag_start_world = mpos
			elif mode == InteractMode.RUN:
				var mpos = camera.mouse_world_position()
				var h = get_object_under(mpos)
				if h is Transition:
					simulation.fire(h)
		elif !event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if mode == InteractMode.GRAB_VERTEX:
				switch_mode(InteractMode.SELECT)
			elif mode == InteractMode.ROTATE_TRANSITION:
				switch_mode(InteractMode.SELECT)
			elif mode == InteractMode.GRAB_ARC:
				switch_mode(InteractMode.SELECT)
			elif mode == InteractMode.SELECT:
				selected = dragged
				dragged = null
				drag_start = Vector2.INF
				drag_start_world = Vector2.INF
				
				reset_selection_vis()
				if selected is Place:
					place_sel.visible = true
					place_sel.position = selected.position
				elif selected is Transition:
					transition_sel.visible = true
					transition_sel.position = selected.position
					transition_sel.rotation = selected.rotation
				elif selected is Arc:
					arc_sel.visible = true
					arc_sel.curve = selected.get_curve()
			elif mode == InteractMode.CONNECT_ARC:
				var mpos = camera.mouse_world_position()
				var end = diagram.get_vertex_under(mpos)
				if dragged != null and end != null:
					diagram.connect_arc(dragged, end)
				dragged = null
				arc_vis.visible = false
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			if mode == InteractMode.SELECT:
				var mpos = camera.mouse_world_position()
				var obj = get_object_under(mpos)
				if obj is Arc:
					obj.remove_tween()
					force_hover_update()
	elif event is InputEventMouseMotion:
		var mpos = camera.mouse_world_position()
		if mode == InteractMode.PUT_PLACE:
			place_vis.position = mpos
		elif mode == InteractMode.PUT_TRANSITION:
			transition_vis.position = mpos
		elif mode == InteractMode.SELECT:
			if dragged != null and (mouse_pos_vp() - drag_start).length_squared() > 10 ** 2:
				if dragged is Vertex:
					grabbed_vertex = dragged
					
					if hovering_rotate_handle(drag_start_world, grabbed_vertex):
						var rotation_offset = (drag_start_world - grabbed_vertex.position).angle()
						initial_rotation = grabbed_vertex.rotation - rotation_offset
						switch_mode(InteractMode.ROTATE_TRANSITION)
						return
					
					switch_mode(InteractMode.GRAB_VERTEX)
					return
				elif dragged is Arc:
					grabbed_arc = dragged
					switch_mode(InteractMode.GRAB_ARC)
					return
			var h = get_object_under(mpos)
			for arc in diagram.arcs:
				arc.hovered = arc == h
			for transition in diagram.transitions:
				transition.hovered = transition == h
				transition_sel.rotate_handle_hovered = false
			for place in diagram.places:
				place.hovered = place == h
			if hovering_rotate_handle(mpos, selected):
				selected.hovered = false
				transition_sel.rotate_handle_hovered = true
		elif mode == InteractMode.GRAB_VERTEX:
			diagram.move_vertex(grabbed_vertex, mpos)
		elif mode == InteractMode.GRAB_ARC:
			grabbed_arc.set_tween(mpos)
		elif mode == InteractMode.CONNECT_ARC:
			arc_vis.end_pos = mpos
		elif mode == InteractMode.ROTATE_TRANSITION:
			grabbed_vertex.look_at(mpos)
			grabbed_vertex.rotation = fmod(grabbed_vertex.rotation + initial_rotation, TAU)
			transition_sel.rotation = grabbed_vertex.rotation
	elif event is InputEventKey:
		if mode == InteractMode.SELECT:
			if event.keycode == Key.KEY_BACKSPACE and event.pressed:
				if selected is Vertex:
					diagram.delete_vertex(selected)
				elif selected is Arc:
					diagram.delete_arc(selected)
				selected = null
				dragged = null
				reset_selection_vis()
			elif event.keycode == Key.KEY_UP and event.pressed:
				if selected is Place:
					selected.initial_tokens += 1
				elif selected is Arc:
					selected.weight += 1
			elif event.keycode == Key.KEY_DOWN and event.pressed:
				if selected is Place:
					selected.initial_tokens -= 1
				elif selected is Arc:
					selected.weight -= 1
		if event.keycode == Key.KEY_A and event.pressed:
			switch_mode(InteractMode.PUT_PLACE)
		elif event.keycode == Key.KEY_D and event.pressed:
			switch_mode(InteractMode.PUT_TRANSITION)
		elif event.keycode == Key.KEY_W and event.pressed:
			switch_mode(InteractMode.CONNECT_ARC)
		elif event.keycode == Key.KEY_ESCAPE and event.pressed:
			switch_mode(InteractMode.SELECT)
		elif event.keycode == Key.KEY_R and event.pressed:
			switch_mode(InteractMode.RUN)

func force_hover_update(): # HACK: update hover with synthetic motion event
	_input(InputEventMouseMotion.new())

func get_object_under(pos: Vector2) -> Object:
	var vertex = diagram.get_vertex_under(pos)
	if vertex != null:
		return vertex
	var arc = diagram.get_arc_under(pos)
	if arc != null:
		return arc
	return null

func hovering_rotate_handle(pos: Vector2, o: Object) -> bool:
	if not o is Transition:
		return false
	var hd = (pos - o.position).length()
	if abs(hd - (Place.BOX_RADIUS - 20)) < 15:
		return true
	return false

func mouse_pos_vp() -> Vector2:
	return get_viewport().get_mouse_position()

func reset_selection_vis():
	place_sel.visible = false
	transition_sel.visible = false
	arc_sel.visible = false

func reset_hovered():
	for arc in diagram.arcs:
		arc.hovered = false
	for place in diagram.places:
		place.hovered = false
	for transition in diagram.transitions:
		transition.hovered = false
