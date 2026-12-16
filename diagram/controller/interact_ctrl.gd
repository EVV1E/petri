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
@onready var arc_vis: Node2D = $ArcVis
@onready var transition_vis: Node2D = $TransitionVis

signal mode_changed

var selected: Object = null:
	set(val):
		selected = val
		for arc in diagram.arcs:
			arc.selected = arc == selected
		for place in diagram.places:
			place.selected = place == selected
		for transition in diagram.transitions:
			transition.selected = transition == selected

var drag_start_world: Vector2 = Vector2.INF
var drag_start: Vector2 = Vector2.INF # mouse location when starting drag (vp coords, not world)
var dragged: Object = null

var initial_rotation: float = 0

var grabbed_vertex: Vertex = null
var grabbed_arc: Arc = null

var accum_scroll_delta: float = 0

func _ready() -> void:
	# Custom standard cursors
	Input.set_custom_mouse_cursor(preload("res://cursor/pointer.png"), Input.CURSOR_POINTING_HAND, Vector2(8, 3.5))
	Input.set_custom_mouse_cursor(preload("res://cursor/drag.png"), Input.CURSOR_DRAG, Vector2(11.5, 12.5))
	Input.set_custom_mouse_cursor(preload("res://cursor/forbidden.png"), Input.CURSOR_FORBIDDEN, Vector2(9.5, 10.5))
	Input.set_custom_mouse_cursor(preload("res://cursor/wait.png"), Input.CURSOR_BUSY, Vector2(9.5, 11))
	
	# Misused cursor shapes
	Input.set_custom_mouse_cursor(preload("res://cursor/arc.png"), Input.CURSOR_CROSS, Vector2(12.5, 12.5))
	Input.set_custom_mouse_cursor(preload("res://cursor/place.png"), Input.CURSOR_FDIAGSIZE, Vector2(2.5, 3.5))
	Input.set_custom_mouse_cursor(preload("res://cursor/transition.png"), Input.CURSOR_BDIAGSIZE, Vector2(2.5, 3.5))
	
	# Normal arrow cursor
	# Set this here because on Wayland somehow the last registered cursor is the one set initially.
	Input.set_custom_mouse_cursor(preload("res://cursor/arrow.png"), Input.CURSOR_ARROW, Vector2(2.5, 3.5))
	
	simulation.started_firing.connect(update_cursor)
	simulation.finished_firing.connect(update_cursor)
	
	var vp = get_viewport() as DiagramViewport
	vp.mouse_exited.connect(reset_hovered) # HACK: Make sure nothing appears hovered when mouse exits diagram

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
		reset_hovered()
	elif old == InteractMode.GRAB_VERTEX:
		grabbed_vertex = null
	elif old == InteractMode.GRAB_ARC:
		grabbed_arc = null
	elif old == InteractMode.CONNECT_ARC:
		dragged = null
		arc_vis.visible = false
	elif old == InteractMode.ROTATE_TRANSITION:
		(grabbed_vertex as Transition).show_handle = false
		grabbed_vertex = null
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
		var transition = (grabbed_vertex as Transition)
		transition.show_handle = true
		transition.handle_hovered = true
	
	update_cursor()
	force_hover_update()
	
	mode_changed.emit(mode)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed:
			_on_mouse_pressed(event)
		else:
			_on_mouse_released(event)
	elif event is InputEventMouseMotion:
		update_cursor()
		_on_mouse_moved(event)
	elif event is InputEventKey:
		if event.pressed and event.get_modifiers_mask() == 0:
			_on_key_pressed(event)
	elif event is InputEventPanGesture:
		accum_scroll_delta += event.delta.y
		if abs(accum_scroll_delta) > 10:
			var scroll_event = InputEventMouseButton.new()
			scroll_event.pressed = true
			if accum_scroll_delta < 0:
				scroll_event.button_index = MOUSE_BUTTON_WHEEL_UP
			else:
				scroll_event.button_index = MOUSE_BUTTON_WHEEL_DOWN
			_input(scroll_event)
			accum_scroll_delta = 0

func _on_mouse_pressed(event: InputEventMouseButton):
	if event.button_index == MOUSE_BUTTON_WHEEL_UP:
		camera.mouse_zoom_in()
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		camera.mouse_zoom_out()
	elif event.button_index == MOUSE_BUTTON_LEFT:
		_on_left_click(event)
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		_on_right_click(event)

func _on_left_click(_event: InputEventMouseButton):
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

func _on_right_click(_event: InputEventMouseButton):
	if mode == InteractMode.SELECT:
		var mpos = camera.mouse_world_position()
		var obj = get_object_under(mpos)
		if obj is Arc:
			obj.remove_tween()
			force_hover_update()

func _on_mouse_released(event: InputEventMouseButton):
	if event.button_index == MOUSE_BUTTON_LEFT:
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
		elif mode == InteractMode.CONNECT_ARC:
			var mpos = camera.mouse_world_position()
			var end = diagram.get_vertex_under(mpos)
			if dragged != null and end != null:
				diagram.connect_arc(dragged, end)
			dragged = null
			arc_vis.visible = false

func _on_mouse_moved(event: InputEventMouseMotion):
	var mpos = camera.mouse_world_position()
	if mode == InteractMode.PUT_PLACE:
		place_vis.position = mpos
	elif mode == InteractMode.PUT_TRANSITION:
		transition_vis.position = mpos
	elif mode == InteractMode.SELECT:
		_on_mouse_moved_select_mode(event)
	elif mode == InteractMode.GRAB_VERTEX:
		diagram.move_vertex(grabbed_vertex, mpos)
	elif mode == InteractMode.GRAB_ARC:
		grabbed_arc.set_tween(mpos)
	elif mode == InteractMode.CONNECT_ARC:
		arc_vis.end_pos = mpos
		var end = diagram.get_vertex_under(mpos)
		arc_vis.connectable = diagram.could_connect_arc(dragged, end)
	elif mode == InteractMode.ROTATE_TRANSITION:
		grabbed_vertex.look_at(mpos)
		grabbed_vertex.rotation = fmod(grabbed_vertex.rotation + initial_rotation, TAU)

func _on_mouse_moved_select_mode(_event: InputEventMouseMotion):
	var mpos = camera.mouse_world_position()
	if dragged != null and (mouse_pos_vp() - drag_start).length_squared() > 10 ** 2:
		_on_dragged_select_mode()
	var h = get_object_under(mpos)
	for arc in diagram.arcs:
		arc.hovered = arc == h
	for transition in diagram.transitions:
		transition.hovered = transition == h
		transition.handle_hovered = false
	for place in diagram.places:
		place.hovered = place == h
	if hovering_rotate_handle(mpos, selected):
		selected.hovered = false
		(selected as Transition).handle_hovered = true

func _on_dragged_select_mode() -> bool:
	if dragged is Vertex:
		grabbed_vertex = dragged
		
		if hovering_rotate_handle(drag_start_world, grabbed_vertex):
			var rotation_offset = (drag_start_world - grabbed_vertex.position).angle()
			initial_rotation = grabbed_vertex.rotation - rotation_offset
			switch_mode(InteractMode.ROTATE_TRANSITION)
			return true
		
		switch_mode(InteractMode.GRAB_VERTEX)
		return true
	elif dragged is Arc:
		grabbed_arc = dragged
		switch_mode(InteractMode.GRAB_ARC)
		return true
	
	return false

func _on_key_pressed(event: InputEventKey):
	if mode == InteractMode.SELECT:
		_on_key_pressed_select_mode(event)
	if event.keycode == Key.KEY_A:
		switch_mode(InteractMode.PUT_PLACE)
	elif event.keycode == Key.KEY_D:
		switch_mode(InteractMode.PUT_TRANSITION)
	elif event.keycode == Key.KEY_W:
		switch_mode(InteractMode.CONNECT_ARC)
	elif event.keycode == Key.KEY_ESCAPE:
		switch_mode(InteractMode.SELECT)
	elif event.keycode == Key.KEY_R:
		switch_mode(InteractMode.RUN)
	elif event.keycode == Key.KEY_V:
		var data = diagram.serialize()
		print(data)
		
		var ndiagram = Petri.restart()
		ndiagram.ready.connect(func(): ndiagram.deserialize(data))

func _on_key_pressed_select_mode(event: InputEventKey):
	if event.keycode == Key.KEY_BACKSPACE:
		if selected is Vertex:
			diagram.delete_vertex(selected)
		elif selected is Arc:
			diagram.delete_arc(selected)
		selected = null
		dragged = null
	elif event.keycode == Key.KEY_UP:
		if selected is Place:
			selected.initial_tokens += 1
		elif selected is Arc:
			selected.weight += 1
	elif event.keycode == Key.KEY_DOWN:
		if selected is Place:
			selected.initial_tokens -= 1
		elif selected is Arc:
			selected.weight -= 1
	elif event.keycode == Key.KEY_PAGEUP:
		if selected is Place or selected is Transition:
			diagram.set_id(selected, selected.id + 1)
	elif event.keycode == Key.KEY_PAGEDOWN:
		if selected is Place or selected is Transition:
			diagram.set_id(selected, selected.id - 1)

func update_cursor():
	if mode == InteractMode.PUT_PLACE:
		Input.set_default_cursor_shape(Input.CURSOR_FDIAGSIZE)
	elif mode == InteractMode.PUT_TRANSITION:
		Input.set_default_cursor_shape(Input.CURSOR_BDIAGSIZE)
	elif mode == InteractMode.CONNECT_ARC:
		Input.set_default_cursor_shape(Input.CURSOR_CROSS)
	elif mode == InteractMode.GRAB_VERTEX:
		Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	elif mode == InteractMode.RUN:
		if simulation.firing != null:
			Input.set_default_cursor_shape(Input.CURSOR_BUSY)
			return
		Input.set_default_cursor_shape()
		var mpos = camera.mouse_world_position()
		var h = get_object_under(mpos)
		if h is Transition:
			if simulation.is_live(h):
				Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
			else:
				Input.set_default_cursor_shape(Input.CURSOR_FORBIDDEN)
	else:
		Input.set_default_cursor_shape()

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

func reset_hovered():
	for arc in diagram.arcs:
		arc.hovered = false
	for place in diagram.places:
		place.hovered = false
	for transition in diagram.transitions:
		transition.hovered = false
