extends Node3D
class_name InventoryInteraction
enum Type{TOOLS, GEMS}
@export var interaction_zone: Interactable
@export var starting_tools: Array[Tool]
var tools_for_trade: Dictionary[int, Array]
@export var trade_type: Type = Type.GEMS

func _ready() -> void:
	if not multiplayer.is_server(): return

func open_inventory(player_id: int) -> void:
	var player: Player = Players.get_player(player_id)
	if trade_type == Type.GEMS:
		player.inventory.swap_visibility.rpc_id(player_id, true)
	if trade_type == Type.TOOLS:
		if player_id not in tools_for_trade:
			tools_for_trade[player_id] = starting_tools
		player.inventory.setup_trade(tools_for_trade[player_id])
		player.inventory.show_trade.rpc_id(player_id)

func close_inventory(player_id: int) -> void:
	var player: Player = Players.get_player(player_id)
	if trade_type == Type.GEMS:
		player.inventory.swap_visibility.rpc_id(player_id,false)

func save_loadout() -> void: pass 
