class_name GameSimulator
extends Node

## Motor de simulação do jogo em GDScript.
## Responsável por avançar o estado do jogo quadro a quadro de forma determinística.

signal simulation_stepped(state)

func simulate(state: GameState, inputs: Array) -> void:
	# Round encerrado — não simula mais
	if state.round_result != GameState.RoundResult.Ongoing:
		return

	# Hitstop: congela a simulação mas avança o frame
	if state.hitstop_frames > 0:
		state.hitstop_frames -= 1
		state.frame += 1
		return

	var p1: PlayerState = state.players[0]
	var p2: PlayerState = state.players[1]

	# Atualiza o buffer de comandos
	p1.input_buffer.push(inputs[0], p1.facing)
	p2.input_buffer.push(inputs[1], p2.facing)

	# Atualiza a regeneração de stamina e decaimento de stun
	for p in state.players:
		p.stamina_movement = min(p.stamina_movement + 4, 1000)
		p.stamina_attack = min(p.stamina_attack + 4, 1000)
		p.stamina_defense = min(p.stamina_defense + 4, 1000)
		if p.exhaust_movement_frames > 0: p.exhaust_movement_frames -= 1
		if p.exhaust_attack_frames > 0: p.exhaust_attack_frames -= 1
		if p.exhaust_defense_frames > 0: p.exhaust_defense_frames -= 1
		
		# Decaimento de Stun (Tontura)
		if p.action_state != PlayerActionState.Dizzy:
			if p.stun_decay_timer > 0: 
				p.stun_decay_timer -= 1
			elif p.stun_meter > 0:
				p.stun_meter = max(p.stun_meter - 4, 0)

	# Atualiza lógica, estados e física
	PlayerStateMachine.update(p1, inputs[0], p2)
	PlayerStateMachine.update(p2, inputs[1], p1)
	
	for i in [0, 1]:
		var p = state.players[i]
		if p.spawn_projectile_request:
			var move = p.spawn_projectile_request
			var proj = ProjectileState.new()
			proj.owner_id = i
			
			# Lógica de offset relativa ao pivot do chão do POC
			var offset_x = FixedMath.to_fixed(80.0) * p.facing
			var offset_y = FixedMath.to_fixed(-120.0)
			proj.x = p.x + offset_x
			proj.y = p.y + offset_y
			proj.velocity_x = move.projectile_speed_x * p.facing
			
			# Usa a primeira hitbox do move como base
			if move.hitboxes.size() > 0:
				var hb = move.hitboxes[0]
				proj.active_hitbox = Rect2i(0, 0, hb.size.x, hb.size.y)
			else:
				proj.active_hitbox = Rect2i(0, 0, 50, 50)
				
			proj.name = move.projectile_name
			proj.facing = p.facing
			proj.active = true
			
			# Limpa request e adiciona
			state.projectiles.append(proj)
			p.spawn_projectile_request = null

	MovementSystem.update(p1, inputs[0])
	MovementSystem.update(p2, inputs[1])

	MovementSystem.update_facing(p1, p2)

	# Ajusta as caixas de colisão
	_update_boxes(p1)
	_update_boxes(p2)

	# Resolve movimentação de projéteis e suas colisões
	ProjectileManager.update(state)
	
	# Resolve colisões de personagens
	PushboxSystem.resolve(state)
	CollisionSystem.resolve(state)

	# Lógica de Combos
	for i in range(state.players.size()):
		var p: PlayerState = state.players[i]
		if p.hitstun_frames <= 0 and p.action_state != PlayerActionState.Hitstun:
			p.combo_count = 0

	# Lógica de round
	_check_round_end(state)

	state.frame += 1
	simulation_stepped.emit(state)

func _update_boxes(p: PlayerState) -> void:
	var is_crouching: bool = p.action_state == PlayerActionState.Crouching
	var height: int = FixedMath.to_fixed(100.0 if is_crouching else 160.0)
	var width: int = FixedMath.to_fixed(60.0)
	
	p.hurtbox.position = Vector2i(p.x - width/2, p.y - height)
	p.hurtbox.size = Vector2i(width, height)

	p.pushbox = p.hurtbox

func _check_round_end(state: GameState) -> void:
	var p1: PlayerState = state.players[0]
	var p2: PlayerState = state.players[1]
	var p1_dead: bool = p1.health <= 0
	var p2_dead: bool = p2.health <= 0

	if p1_dead and p2_dead:
		state.round_result = GameState.RoundResult.Draw
	elif p2_dead:
		state.round_result = GameState.RoundResult.Player1Wins
	elif p1_dead:
		state.round_result = GameState.RoundResult.Player2Wins
