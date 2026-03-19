extends Node2D

@onready var player1_node = $Stage/P1
@onready var player2_node = $Stage/P2
@onready var simulator = GameSimulator.new()

var game_state: GameState
var projectile_drawer: Node2D
var p1_input_node: PlayerNetworkInput
var p2_input_node: PlayerNetworkInput

func _ready():
	game_state = GameState.new()
	
	# Posições iniciais (em ponto fixo)
	game_state.players[0].x = FixedMath.to_fixed(400.0)
	game_state.players[0].y = FixedMath.to_fixed(600.0)
	game_state.players[0].facing = 1
	
	game_state.players[1].x = FixedMath.to_fixed(880.0)
	game_state.players[1].y = FixedMath.to_fixed(600.0)
	game_state.players[1].facing = -1
	
	player1_node.player_id = 0
	player2_node.player_id = 1
	
	add_to_group("network_sync")
	
	# Instancia o HUD de Debug / Vida
	var hud_script = load("res://src/nodes/HUDNode.gd")
	var hud = hud_script.new()
	hud.game_state = game_state
	
	var canvas = CanvasLayer.new()
	canvas.add_child(hud)
	
	projectile_drawer = Node2D.new()
	projectile_drawer.set_script(load("res://src/nodes/ProjectileDrawer.gd"))
	projectile_drawer.game_state = game_state
	# Z-index alto para ficar sobre os lutadores e cenário
	projectile_drawer.z_index = 100 
	add_child(projectile_drawer)
	
	add_child(canvas)
	
	# Sincroniza visual inicial
	_update_visuals()
	
	# Nodes de Input customizados para contornar single-authority de Rollback
	var p2_id = 1
	if multiplayer.is_server():
		var remote_peers = SyncManager.get_player_peer_ids()
		if remote_peers.size() > 0:
			p2_id = remote_peers[0]
	else:
		p2_id = multiplayer.get_unique_id()
			
	var is_offline = multiplayer.get_peers().is_empty()
	
	p1_input_node = PlayerNetworkInput.new()
	p1_input_node.name = "P1Input"
	p1_input_node.set_multiplayer_authority(1)
	p1_input_node.input_prefix = "p1_" if is_offline else ("p1_" if p1_input_node.get_multiplayer_authority() == multiplayer.get_unique_id() else "p2_")
	p1_input_node.add_to_group("network_sync")
	add_child(p1_input_node)

	p2_input_node = PlayerNetworkInput.new()
	p2_input_node.name = "P2Input"
	p2_input_node.set_multiplayer_authority(p2_id)
	p2_input_node.input_prefix = "p2_" if is_offline else ("p1_" if p2_input_node.get_multiplayer_authority() == multiplayer.get_unique_id() else "p2_")
	p2_input_node.add_to_group("network_sync")
	add_child(p2_input_node)
	
	if multiplayer.is_server():
		SyncManager.start()

func _network_process(_input: Dictionary) -> void:
	var pi1 = PlayerInput.new()
	var pi2 = PlayerInput.new()
	
	var in1 = p1_input_node.current_input
	var in2 = p2_input_node.current_input
	
	pi1.direction = _get_relative_direction(in1, game_state.players[0].facing)
	pi1.punch = in1.get("punch", false)
	pi1.kick = in1.get("kick", false)
	pi1.special = in1.get("special", false)
	
	pi2.direction = _get_relative_direction(in2, game_state.players[1].facing)
	pi2.punch = in2.get("punch", false)
	pi2.kick = in2.get("kick", false)
	pi2.special = in2.get("special", false)
	
	var inputs_arr = [pi1, pi2]
	simulator.simulate(game_state, inputs_arr)
	
	if game_state.round_result != GameState.RoundResult.Ongoing:
		get_tree().reload_current_scene()
		return
	
	_update_visuals()

func _update_visuals():
	player1_node.update_from_state(game_state.players[0])
	player2_node.update_from_state(game_state.players[1])
	if projectile_drawer:
		projectile_drawer.queue_redraw()

func _save_state() -> Dictionary:
	return game_state.to_dict()

func _load_state(state: Dictionary) -> void:
	game_state.from_dict(state)
	_update_visuals()

func _get_relative_direction(in_dict: Dictionary, facing: int) -> int:
	var left = in_dict.get("left", false)
	var right = in_dict.get("right", false)
	var up = in_dict.get("up", false)
	var down = in_dict.get("down", false)
	
	var fwd = right if facing == 1 else left
	var bck = left if facing == 1 else right
	
	if up and bck: return Direction.UpBack
	if up and fwd: return Direction.UpForward
	if up: return Direction.Up
	if down and bck: return Direction.DownBack
	if down and fwd: return Direction.DownForward
	if down: return Direction.Down
	if bck: return Direction.Back
	if fwd: return Direction.Forward
	return Direction.Neutral
