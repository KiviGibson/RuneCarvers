extends CustomNode
class_name Inventory

# UI Connection in players 
var gem_ui: EscapableUI: 
	set(value):
		if value:
			value.closed.connect(set_player_gems)
		if gem_ui:
			gem_ui.closed.disconnect(set_player_gems)
		gem_ui = value

var gem_slots: Array[GemOption]:
	set(value):
		for gem in gem_slots:
			if gem:
				gem.on_button_press.disconnect(on_gem_pressed)
		for gem in value:
			if gem:
				gem.on_button_press.connect(on_gem_pressed)
		gem_slots = value

var search_menu: SearchMenu:
	set(value):
		if search_menu:
			search_menu.gem_selected.disconnect(set_gem)
			search_menu.gem_removed.disconnect(remove_sub_gem)
		if value:
			value.gem_selected.connect(set_gem)
			value.gem_removed.connect(remove_sub_gem)
		search_menu = value

var trader: Trader: 
	set(value):
		if trader:
			trader.closed.disconnect(func(): finish_trade.rpc_id(1))
		if value:
			value.closed.connect(func(): finish_trade.rpc_id(1))
		trader = value

@export_group("Gems")
@export var main_gem: Gem # on -1
@export var sub_gems: Array[Gem] = [null, null, null]# from 0 to 2
@export var avilable_gems: Array[Gem] # list of avilebility
var currently_swapped: int = -1


@export_group("Tools")
@export var equiped_tools: Array[Tool]
@export var backpack_tools: Array[Tool]

func get_gem_list(main: bool) -> Array[Gem]:
	var res: Array[Gem] = []
	if main:
		for gem in avilable_gems:
			if gem.gem_type == Gem.type.main:
				res.append(gem)
		return res

	for gem in avilable_gems:
		match gem.gem_type:
			Gem.type.except:
				if gem.identity == main_gem.identity: continue
				res.append(gem)
			Gem.type.colorless:
				res.append(gem)
			Gem.type.only:
				if gem.identity == main_gem.identity: res.append(gem)
	return res

func set_gem(gem: Gem) -> void:
	if currently_swapped == -1: set_main_gem(gem)
	else: set_sub_gem(gem, currently_swapped)
	show_search_options.rpc_id(multiplayer.get_remote_sender_id(), false)

func set_main_gem(gem: Gem) -> void:
	main_gem = gem
	for i in range(len(sub_gems)):
		remove_sub_gem(i)
	gem_slots[0].gem = gem

func set_sub_gem(gem: Gem, idx: int) -> void:
	avilable_gems.erase(gem)
	if sub_gems[idx] != null:
		avilable_gems.append(sub_gems[idx]) # if occupied release to avilable group
	sub_gems[idx] = gem
	gem_slots[idx+1].gem = gem

func remove_sub_gem(idx: int) -> void: 
	if sub_gems[idx] == null: return
	avilable_gems.append(sub_gems[idx])
	sub_gems[idx] = null
	gem_slots[idx+1].gem = null

## Applying

@rpc("any_peer", "call_local", "reliable")
func remove_all_effects() -> void:
	for key in host.effects.keys():
		if not host.effects[key].temporary:
			host.remove_effect(key)
			
@rpc("any_peer", "call_local", "reliable")
func give_effects() -> void:
	host.add_passive(main_gem.passive)
	for gem in sub_gems:
		if gem != null:
			host.add_passive(gem.passive)

func set_player_gems() -> void:
	remove_all_effects.rpc_id(1)
	give_effects.rpc_id(1)

## UI

@rpc("authority", "call_local", "reliable")
func swap_visibility(value: bool) -> void:
	gem_ui.visible = value
	if value: 
		EscapeManager.currently_cancellable_ui = gem_ui
	elif EscapeManager.currently_cancellable_ui == gem_ui: 
		EscapeManager.currently_cancellable_ui = null

func on_gem_pressed(idx: int = -1) -> void:
	swap_gem.rpc_id(1, idx)

@rpc("any_peer", "call_local", "reliable")
func swap_gem(idx: int = -1) -> void:
	var list_of_gems: Array[Gem] = get_gem_list(idx == -1)
	search_menu.set_gem_options(list_of_gems)
	show_search_options.rpc_id(multiplayer.get_remote_sender_id(), true)
	currently_swapped = idx

@rpc("authority", "call_local", "reliable")
func show_search_options(value: bool) -> void:
	search_menu.visible = value


func setup_trade(trader_tools: Array[Tool]) -> void:
	trader.set_trader_tools(trader_tools)
	trader.set_plyer_tools(equiped_tools, backpack_tools)
	trader.setup()

# Open visual for trading UI
@rpc("authority", "call_local", "reliable")
func show_trade() -> void: 
	trader.visible = true
	EscapeManager.currently_cancellable_ui = trader

# As UI hides
@rpc("any_peer", "call_local", "reliable")
func finish_trade() -> void:
	if not multiplayer.is_server(): return
	var new_tool_list = trader.get_player_tools()
	equiped_tools = new_tool_list.slice(0, 4, 1)
	backpack_tools = new_tool_list.slice(4, 6, 1)
