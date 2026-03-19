extends Control

@onready var local_button = $MarginContainer/VBoxContainer/LocalButton
@onready var online_button = $MarginContainer/VBoxContainer/OnlineButton

func _ready():
	local_button.pressed.connect(_on_local_pressed)
	online_button.pressed.connect(_on_online_pressed)

func _on_local_pressed():
	# Força a malha de rede de volta para o padrão Offline síncrono da Godot 4
	var off_peer = OfflineMultiplayerPeer.new()
	multiplayer.multiplayer_peer = off_peer
	
	# Vai direto para o jogo offline
	get_tree().change_scene_to_file("res://src/nodes/MainGame.tscn")

func _on_online_pressed():
	# Vai para o Lobby procurar/criar sala
	get_tree().change_scene_to_file("res://src/nodes/Lobby.tscn")
