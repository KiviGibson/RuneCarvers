extends Control


signal player_connected(peer_id: int)
@warning_ignore("unused_signal")
signal player_disconnnected(peer_id: int)

@onready var title_panel : Control 
@onready var menu_panel : Control
@onready var error_label : Label
@onready var ip_input : LineEdit
@onready var port_input : LineEdit

var ip : String
var port : int
const max_connected := 2
var player_count := 0
var client: int
var entered : bool = false


@onready var host_puppet : TextureRect
@onready var client_puppet : TextureRect
var host_character : int = 0     # 1 - winiary 0 - kielecki  (host)

func _ready() -> void:
	title_panel = %"TitlePanel"
	menu_panel = %"MenuPanel"
	error_label = %"ErrorLabel"
	ip_input = %"InputIP"
	port_input = %"InputPort"
	host_puppet = %"HostPuppet"
	client_puppet = %"ClientPuppet"
	
	menu_panel.visible = false
	title_panel.visible = true
	
	ip = ip_input.text
	port = int(port_input.text)
	_on_change_puppets_pressed()
	
	player_connected.connect(player_joined)
	multiplayer.connected_to_server.connect(_on_player_connected_ok)
	multiplayer.peer_connected.connect(_player_connected)

func _show_menu_panel() -> void:
	menu_panel.visible = true
	title_panel.visible = false
	entered = true

func _input(event: InputEvent) -> void:
	if not entered and event.is_pressed():
		_show_menu_panel()

func _on_host_button_pressed() -> void:
	var peer := ENetMultiplayerPeer.new()
	if _is_valid_port(port_input.text) == false: return
	var error := peer.create_server(int(port_input.text), max_connected)
	if error: return
	multiplayer.multiplayer_peer = peer
	player_connected.emit(1)

func _on_join_button_pressed() -> void:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(ip, int(port))
	if error: return
	multiplayer.multiplayer_peer = peer

func _on_settings_button_pressed() -> void:
	pass # TODO: settings panel

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func _on_input_ip_text_changed(new_ip: String) -> void:
	error_label.text = ""
	if _is_valid_ip(new_ip):
		ip = new_ip

func _on_input_port_text_changed(new_port: String) -> void:
	error_label.text = ""
	if _is_valid_port(new_port):
		port = int(new_port)

func _on_player_connected_ok() -> void:
	error_label.text = str(multiplayer.get_unique_id())

func _player_connected(id: int) -> void:
	if not multiplayer.is_server(): return
	player_connected.emit(id)
	client = id
	
func player_joined(id: int) -> void:
	print("Player joined: " + str(id))
	if id == 1: return
	load_game.rpc("res://scenes/game_scene/game.tscn")

@rpc("call_local", "reliable")
func load_game(game_scene: String) -> void:
	menu_panel.visible = false
	get_tree().change_scene_to_file(game_scene)

@rpc("any_peer", "call_local", "reliable")
func player_loaded() -> void:
	if not multiplayer.is_server(): return
	player_count += 1
	if player_count == 2:
		$/root/Game.start_game(client)
		player_count = 0


func _show_error_message(err : String) -> void: # show error/warning
	error_label.text = err
	error_label.visible = true

func _is_valid_ip(new_ip: String) -> bool:
	var parts := new_ip.split(".")
	if parts.size() != 4:
		return false
	for part in parts:
		if part.is_empty() or not part.is_valid_int():
			return false
		if part.begins_with("-") or part.begins_with("+"):
			return false
		if part.length() > 1 and part.begins_with("0"):
			return false  
		if part.to_int() > 255:
			return false
	return true

func _is_valid_port(text: String) -> bool:
	text = text.strip_edges()
	if text.is_empty() or not text.is_valid_int():
		return false
	if text.begins_with("-") or text.begins_with("+"):
		return false
	var p := text.to_int()
	return p >= 1 and p <= 65535


func _on_change_puppets_pressed() -> void:
	var texture : Texture2D = host_puppet.texture
	host_puppet.texture = client_puppet.texture
	client_puppet.texture = texture
	if host_character == 1:
		host_character = 0
	else:
		host_character = 1
	print(str(host_character))
	


func _on_load_button_pressed() -> void:
	pass # Replace with function body.
