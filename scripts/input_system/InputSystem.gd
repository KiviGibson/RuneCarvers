extends Node
class_name InputSystem

# Interface do zastosowania
signal carved_symbol(value: int)
signal movement_vector_change(value: Vector2)
signal interact()
signal activation(value: bool)
signal target_vector_change(value: Vector2)
signal carving_change(state: bool)
signal run_input()
signal jump_input()
signal switch_targeting()
# Dodanie sygnału esc_key

var owner_id: int ## Coop requirement
var hold_carving: bool = true ## Accessability feature (switch/hold)
var next_carving_state: bool = true ## for (switch) accessability feature
var dead_zone: float = 0.05

# Targeting
var target_vector: Vector2
var up: float = 0
var down:float = 0
var left: float = 0
var right: float = 0
# Multiplayer state
var is_in_carving_state: bool = false: 
	set(value):
		carving_change.emit(value)
		is_in_carving_state = value

# Funkcja lokalna
func _process(_delta: float) -> void:
	if multiplayer.get_unique_id() != owner_id: return
	movement_input.rpc_id(1, Vector2(float(right-left), float(up-down)))
	update_targeting.rpc_id(1, target_vector.normalized())

func _input(event: InputEvent) -> void:
	if multiplayer.get_unique_id() != owner_id: return
	if not Options.good_input_device(event.device): return
	EscapeManager.input(event) # Escapable menu
	if event.is_action_pressed("carving"):
		if hold_carving: carving.rpc_id(1, true)
		else: carving.rpc_id(1, next_carving_state)
	elif event.is_action_released("carving"):
		if hold_carving: carving.rpc_id(1, false)
		else: next_carving_state = ! next_carving_state

	if event.is_action_pressed("interact"): interact_rtc.rpc_id(1)
	if event.is_action_pressed("activate"): activate_rune.rpc_id(1, true)
	elif event.is_action_released("activate"): activate_rune.rpc_id(1, false)
	
	if event.is_action_pressed("carve_up"): carving_input.rpc_id(1, 0)
	if event.is_action_pressed("carve_down"): carving_input.rpc_id(1, 1)
	if event.is_action_pressed("carve_left"): carving_input.rpc_id(1, 2)
	if event.is_action_pressed("carve_right"): carving_input.rpc_id(1, 3)
	if event.is_action_pressed("targeting"): change_targeting.rpc_id(1)
	if event.is_action_pressed("run"): run.rpc_id(1)
	if event.is_action("jump"): if not is_in_carving_state: jump.rpc_id(1)

	if event is InputEventMouseMotion:
		var screen_size: Vector2 = get_viewport().get_visible_rect().size/2
		target_vector = (event.position-screen_size).normalized()
	if event is InputEventKey:
		if event.is_action_pressed("upward"): up = 1
		elif event.is_action_released("upward"): up = 0
		if event.is_action_pressed("downward"): down = 1
		elif event.is_action_released("downward"): down = 0
		
		if event.is_action_pressed("right"): right = 1
		elif event.is_action_released("right"): right = 0
		if event.is_action_pressed("left"): left = 1
		elif event.is_action_released("left"): left = 0
	if event is InputEventJoypadMotion: # Hard coded, becouse why not
		if event.axis == 1:
			if abs(event.axis_value) < dead_zone: up = 0.0
			else: up = snappedf(-event.axis_value, 0.01)
		if event.axis == 0:
			if abs(event.axis_value) < dead_zone: right = 0.0
			else: right = snappedf(event.axis_value, 0.01)
		if event.axis == 3: # Up down
			if abs(event.axis_value) < dead_zone: target_vector.y = 0.0
			else: target_vector.y = snappedf(event.axis_value, 0.01)
		if event.axis == 2: # left right
			if abs(event.axis_value) < dead_zone: target_vector.x = 0.0
			else:target_vector.x = snappedf(event.axis_value, 0.01)

# RPC for server
@rpc("any_peer", "call_local", "unreliable")
func activate_rune(value: bool) -> void:
	activation.emit(value)

@rpc("any_peer", "call_local", "unreliable")
func interact_rtc() -> void:
	interact.emit()

@rpc("any_peer", "call_local", "reliable")
func carving(value: bool) -> void:
	is_in_carving_state = value

@rpc("any_peer", "call_local", "unreliable")
func movement_input(value: Vector2) -> void:
	movement_vector_change.emit(value)
	
@rpc("any_peer", "call_local", "unreliable")
func update_targeting(value: Vector2) -> void:
	target_vector_change.emit(value)

@rpc("any_peer", "call_local", "unreliable_ordered")
func carving_input(value: int) -> void:
	if is_in_carving_state:
		carved_symbol.emit(value)

@rpc("any_peer", "call_local", "unreliable")
func run() -> void:
	run_input.emit()

@rpc("any_peer", "call_local", "unreliable")
func jump() -> void:
	jump_input.emit()

@rpc("any_peer", "call_local", "unreliable")
func change_targeting() -> void:
	switch_targeting.emit()
