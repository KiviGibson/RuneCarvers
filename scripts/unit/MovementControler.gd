extends CharacterBody3D
class_name MovementControler

enum pupet_type{player, enemy}
enum states{normal, running, focus, force}
signal finish_force_movement()
@export var walking_speed: float = 5
@export var running_mult: float = 1.5
@export var focus_mult: float = 0.5
@export var force_mult: float = 8
@export var visible_model: Node3D
@export var type: pupet_type = pupet_type.enemy
var player_added_velocity: Vector3
var current_state: states = states.normal
var distance: float = 0.0
@export var gravity: float = 9.81

# Position
var use_net_sync : bool = false
var predicted : bool = false         # true tylko owner
@export var net_pos: Vector3: set = _set_net_pos
@export var net_yaw: float
@export var net_forced: bool
@export var net_ack: int: set = _set_net_ack
var _got_state : bool= false
var _snap_next : bool = true
var _seq : int = 0
var _history: Dictionary = {}

func _set_net_pos(v: Vector3) -> void:
	net_pos = v
	_got_state = true

func _set_net_ack(v: int) -> void:
	net_ack = v
	if predicted: _reconcile()

func on_local_input(seq: int, move: Vector2, aim: Vector2) -> void:
	_seq = seq
	set_movement_vector(move)
	set_rotation_vector(aim)

func disable_gravity() -> void: gravity = 0.0
func enable_gravity() -> void: gravity = 9.81

func _ready() -> void:
	finish_force_movement.connect(enable_gravity)

func set_movement_vector(value: Vector2) -> void:
	player_added_velocity = Vector3(value.x, 0, -value.y)

func set_rotation_vector(value: Vector2) -> void:
	if value == Vector2.ZERO: return
	if current_state == states.force or net_forced: return
	visible_model.basis.z = Vector3(-value.x, 0, -value.y)
	visible_model.basis.x = Vector3(-value.y, 0, value.x)

func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		_simulate(delta)
		net_pos = global_position
		net_yaw = visible_model.rotation.y
		net_forced = current_state == states.force
	elif predicted:
		if net_forced:
			_history.clear()
		else:
			_simulate(delta)
			_history[_seq] = global_position

func _simulate(delta: float) -> void:
	velocity.y -= gravity * delta
	if current_state == states.force: # FORCE
		forced_movement(delta)
		return
	velocity = player_added_velocity * walking_speed + velocity * Vector3(0, 1, 0)
	match current_state:
		states.running: velocity *= running_mult
		states.focus: velocity *= focus_mult
	move_and_slide()

func _process(delta: float) -> void:
	if multiplayer.is_server() or not use_net_sync or not _got_state: return
	if _snap_next:
		global_position = net_pos
		visible_model.rotation.y = net_yaw
		_snap_next = false
		return
	if predicted and not net_forced: return   
	var t := 1.0 - exp(-15.0 * delta) 
	if global_position.distance_to(net_pos) > 3.0:   # DASH
		global_position = net_pos
	else:
		global_position = global_position.lerp(net_pos, t)
	visible_model.rotation.y = lerp_angle(visible_model.rotation.y, net_yaw, t)

func _reconcile() -> void:
	if net_forced: return
	var mine = _history.get(net_ack)
	if mine == null: return
	for k in _history.keys():
		if k < net_ack: _history.erase(k)
	var err = net_pos - mine 
	#if net_ack % 30 == 0:
	#	print("err=%.3f  lag_ticks=%d  history=%d" % [err.length(), _seq - net_ack, _history.size()]) # test
	if err.length() > 2.0:
		global_position = net_pos
		_history.clear()
	elif err.length() > 0.1:
		var fix = err * 0.2
		global_position += fix
		for k in _history: _history[k] += fix


func forced_movement(delta: float) -> void:
	distance -= delta*force_mult*walking_speed
	if distance <= 0:
		current_state = states.normal
		finish_force_movement.emit()
	move_and_slide()

func dash(vec: Vector2) -> void:
	velocity = Vector3(vec.x, 0, vec.y).normalized()*walking_speed*force_mult
	set_rotation_vector(vec.normalized())
	distance = sqrt(vec.x**2 + vec.y**2)
	current_state = states.force
	disable_gravity()

func jump(vel: float) -> void:
	velocity = velocity* Vector3(1, 0, 1) + vel* Vector3(0, 1, 0)
	enable_gravity()
