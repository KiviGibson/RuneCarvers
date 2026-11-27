extends Node
class_name RuneSequence

signal completed()
signal failed()

@export var targets: Array[RuneTarget]   # kolejność trafień 
@export var slots: Array[int]            # kto trafia i: 0 = host, 1 = ten drugi
@export var fail_on_wrong_hit :bool = true
@export var reset_delay :float = 1.0

var current :int = 0
var locked :bool = false

func _ready() -> void:
	if not multiplayer.is_server(): return
	for t in targets:
		t.hit_by.connect(_on_hit.bind(t))
	_refresh()

func _on_hit(peer_id: int, target: RuneTarget) -> void:
	if locked: return
	var ids := Players.get_player_ids()
	var right_player := slots[current] < ids.size() and ids[slots[current]] == peer_id
	if target == targets[current] and right_player:
		current += 1
		if current >= targets.size(): _finish(true)
		else: _refresh()
	elif fail_on_wrong_hit:
		_finish(false)

func _refresh() -> void:
	for i in targets.size():
		targets[i].hint_slot = slots[i]
		if i < current: targets[i].state = RuneTarget.State.DONE
		elif i == current: targets[i].state = RuneTarget.State.NEXT
		else: targets[i].state = RuneTarget.State.IDLE

func _finish(success: bool) -> void:
	locked = true
	for t in targets:
		t.state = RuneTarget.State.DONE if success else RuneTarget.State.WRONG
	if success:
		completed.emit()
		return
	failed.emit()
	await get_tree().create_timer(reset_delay).timeout
	current = 0
	locked = false
	_refresh()
