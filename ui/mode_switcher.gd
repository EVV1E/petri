extends HBoxContainer

# HACK: This entire code is awful, FIXME later

@onready var b_select: Button = $SelectMode
@onready var b_place: Button = $PlaceMode
@onready var b_transition: Button = $TransitionMode
@onready var b_wire: Button = $WireMode
@onready var b_run: Button = $RunMode

@export var diagram: Diagram
@onready var interact_ctrl: InteractCtrl = diagram.get_interact_ctrl()

func _ready() -> void:
	b_select.pressed.connect(_b_select_pressed)
	b_place.pressed.connect(_b_place_pressed)
	b_transition.pressed.connect(_b_transition_pressed)
	b_wire.pressed.connect(_b_wire_pressed)
	b_run.pressed.connect(_b_run_pressed)
	
	interact_ctrl.mode_changed.connect(_on_mode_changed)
	_on_mode_changed(interact_ctrl.mode)

func _deselect_all():
	b_select.set_pressed_no_signal(false)
	b_place.set_pressed_no_signal(false)
	b_transition.set_pressed_no_signal(false)
	b_wire.set_pressed_no_signal(false)
	b_run.set_pressed_no_signal(false)

func _on_mode_changed(mode: InteractCtrl.InteractMode):
	_deselect_all()
	
	if mode == InteractCtrl.InteractMode.PUT_PLACE:
		b_place.set_pressed_no_signal(true)
	elif mode == InteractCtrl.InteractMode.PUT_TRANSITION:
		b_transition.set_pressed_no_signal(true)
	elif mode == InteractCtrl.InteractMode.CONNECT_ARC:
		b_wire.set_pressed_no_signal(true)
	elif mode == InteractCtrl.InteractMode.RUN:
		b_run.set_pressed_no_signal(true)
	else:
		b_select.set_pressed_no_signal(true)

func _b_select_pressed():
	if not b_select.button_pressed:
		b_select.set_pressed_no_signal(true)
		return
	
	interact_ctrl.switch_mode(InteractCtrl.InteractMode.SELECT)

func _b_place_pressed():
	if not b_place.button_pressed:
		b_place.set_pressed_no_signal(true)
		return
	
	interact_ctrl.switch_mode(InteractCtrl.InteractMode.PUT_PLACE)

func _b_transition_pressed():
	if not b_transition.button_pressed:
		b_transition.set_pressed_no_signal(true)
		return
	
	interact_ctrl.switch_mode(InteractCtrl.InteractMode.PUT_TRANSITION)

func _b_wire_pressed():
	if not b_wire.button_pressed:
		b_wire.set_pressed_no_signal(true)
		return
	
	interact_ctrl.switch_mode(InteractCtrl.InteractMode.CONNECT_ARC)

func _b_run_pressed():
	if not b_run.button_pressed:
		b_run.set_pressed_no_signal(true)
		return
	
	interact_ctrl.switch_mode(InteractCtrl.InteractMode.RUN)
