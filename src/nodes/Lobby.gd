extends Control

const PORT = 10999
const MAX_CLIENTS = 2

@onready var host_button = $HostButton
@onready var join_button = $JoinButton
@onready var ip_input = $IPInput

func _ready():
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func _on_host_pressed():
	host_button.disabled = true
	join_button.disabled = true
	var peer = ENetMultiplayerPeer.new()
	var err = peer.create_server(PORT, MAX_CLIENTS)
	if err != OK:
		print("Error hosting: ", err)
		host_button.disabled = false
		join_button.disabled = false
		return
	multiplayer.multiplayer_peer = peer
	
	print("Hosting on port " + str(PORT))

func _on_join_pressed():
	host_button.disabled = true
	join_button.disabled = true
	
	var target_ip = ip_input.text.strip_edges()
	if target_ip == "": target_ip = "127.0.0.1"
	
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(target_ip, PORT)
	multiplayer.multiplayer_peer = peer
	
	print("Joining " + target_ip + ":" + str(PORT))

func _on_peer_connected(id: int):
	print("Peer connected: ", id)
	SyncManager.add_peer(id)
	
	if multiplayer.is_server():
		# Dá tempo para o Godot terminar de parear o Node RPC do Client e parear o canal
		await get_tree().create_timer(0.5).timeout
		rpc("_load_game")

func _on_peer_disconnected(id: int):
	print("Peer disconnected: ", id)
	SyncManager.remove_peer(id)
	SyncManager.stop()
	get_tree().reload_current_scene()

@rpc("any_peer", "call_local")
func _load_game():
	var game_scene = load("res://src/nodes/MainGame.tscn").instantiate()
	get_tree().root.add_child(game_scene)
	self.queue_free()
