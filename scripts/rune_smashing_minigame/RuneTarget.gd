extends Node3D
class_name RuneTarget

signal hit_by(peer_id: int)

enum State { IDLE, NEXT, DONE, WRONG }

@export var hurtbox: HurtBox
@export var mesh: MeshInstance3D
@export var state: State = State.IDLE: set = _set_state
@export var hint_slot: int = 0: set = _set_hint

var _mat := StandardMaterial3D.new()

func _ready() -> void:
	_mat.emission_enabled = true
	mesh.material_override = _mat
	_apply()
	if multiplayer.is_server():
		hurtbox.got_hit.connect(_on_got_hit)

func _on_got_hit(damage: Damage) -> void:
	if damage.owner is Player:
		hit_by.emit((damage.owner as Player).owner_id)

func _set_state(v: State) -> void:
	state = v
	_apply()

func _set_hint(v: int) -> void:
	hint_slot = v
	_apply()

func _apply() -> void:
	if not is_node_ready(): return
	var c: Color
	match state:
		State.IDLE: c = Color.LIGHT_BLUE
		State.NEXT: c = Color.DARK_SLATE_GRAY
		State.DONE: c = Color.DARK_GREEN
		State.WRONG: c = Color.DARK_RED
	_mat.albedo_color = c
	_mat.emission = c
