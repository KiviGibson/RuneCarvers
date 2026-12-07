extends MultiplayerSpawner
class_name PlayerSapwner

const character_scene: PackedScene = preload("res://scenes/player/Player.tscn")
@export var game_overlay: Control
@export var game_GUI: Control
var _players: Dictionary[int, Player]
var current_pov: int = 0
@export var POV: Array[SubViewportContainer]

func _ready() -> void:
	spawn_function = spawn_player


func spawn_player(id: int) -> Player:
	var tmp: Player = character_scene.instantiate()
	tmp.owner_id = id
	tmp.name = "Player" + str(id)
	tmp.input_system.owner_id = id
	
	# Connecting UI to players
	tmp.carving_system.ui = Hud.get_carving_ui(id)
	tmp.inventory.gem_slots = Hud.get_gem_options(id)
	tmp.camera = Hud.pov_cameras[0] if id == 1 else Hud.pov_cameras[1]
	tmp.hp_bar = Hud.hp_bars[0] if id == 1 else Hud.hp_bars[1]
	tmp.counter_indicator = Hud.counter_labels[0] if id == 1 else Hud.counter_labels[1]
	tmp.stamina_bar = Hud.stamina_bars[0] if id == 1 else Hud.stamina_bars[1]
	tmp.inventory.gem_ui = Hud.gem_views[0] if id == 1 else Hud.gem_views[1]
	tmp.inventory.search_menu = Hud.search_menus[0] if id == 1 else Hud.search_menus[1]
	tmp.inventory.trader = Hud.trader_screens[0] if id == 1 else Hud.trader_screens[1]

	current_pov += 1
	_players[id] = tmp
	return tmp

func get_player(id: int) -> Player: return _players[id]
func get_player_ids() -> Array[int]: return _players.keys()
