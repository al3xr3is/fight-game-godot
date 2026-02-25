extends Node2D

@onready var player1_node = $Stage/P1
@onready var player2_node = $Stage/P2
@onready var simulator = GameSimulator.new()

var game_state: GameState
var projectile_drawer: Node2D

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

func _physics_process(_delta):
	# Captura de inputs (Simplificado para o POC)
	var inputs = [
		_get_player_input(0, game_state.players[0].facing),
		_get_player_input(1, game_state.players[1].facing)
	]
	
	# Avança a simulação
	simulator.simulate(game_state, inputs)
	
	if game_state.round_result != GameState.RoundResult.Ongoing:
		get_tree().reload_current_scene()
		return
	
	# Sincroniza visual
	_update_visuals()

func _update_visuals():
	player1_node.update_from_state(game_state.players[0])
	player2_node.update_from_state(game_state.players[1])
	if projectile_drawer:
		projectile_drawer.queue_redraw()

func _get_player_input(id: int, facing: int) -> PlayerInput:
	var pi = PlayerInput.new()
	var prefix = "p1_" if id == 0 else "p2_"
	
	# Direções globais
	var left = Input.is_action_pressed(prefix + "left")
	var right = Input.is_action_pressed(prefix + "right")
	var up = Input.is_action_pressed(prefix + "up")
	var down = Input.is_action_pressed(prefix + "down")
	
	# Determina fwd (frente) e bck (trás) com base no facing
	var fwd = right if facing == 1 else left
	var bck = left if facing == 1 else right
	
	# Lógica básica de direção relativa
	if up and bck: pi.direction = Direction.UpBack
	elif up and fwd: pi.direction = Direction.UpForward
	elif up: pi.direction = Direction.Up
	elif down and bck: pi.direction = Direction.DownBack
	elif down and fwd: pi.direction = Direction.DownForward
	elif down: pi.direction = Direction.Down
	elif bck: pi.direction = Direction.Back
	elif fwd: pi.direction = Direction.Forward
	else: pi.direction = Direction.Neutral
	
	# Botões
	pi.punch = Input.is_action_pressed(prefix + "punch")
	pi.kick = Input.is_action_pressed(prefix + "kick")
	pi.special = Input.is_action_pressed(prefix + "special")
	
	return pi
