class_name PlayerStateMachine
# Máquina de Estados estática.

## Máquina de Estados que gerencia o comportamento e as ações do jogador em GDScript.

static func update(player: PlayerState, input: PlayerInput, opponent: PlayerState) -> void:
	player.previous_input = player.last_input
	player.last_input = input
	
	if input.punch: player.current_punch_charge += 1
	else: player.current_punch_charge = 0
	
	if input.kick: player.current_kick_charge += 1
	else: player.current_kick_charge = 0

	_update_block_intent(player)

	# HITSTUN
	if player.hitstun_frames > 0:
		player.hitstun_frames -= 1
		if player.action_state != PlayerActionState.Hitstun:
			_change_state(player, PlayerActionState.Hitstun)
		player.frame_in_state += 1
		return
	elif player.action_state == PlayerActionState.Hitstun:
		# Acabou o hitstun
		player.combo_count = 0
		_change_state(player, PlayerActionState.Idle)

	# GUARDSTUN
	if player.guardstun_frames > 0:
		player.guardstun_frames -= 1
		if player.action_state != PlayerActionState.Blocking:
			_change_state(player, PlayerActionState.Blocking)
		player.frame_in_state += 1
		return

	# BLOCK HOLD (Proximity Block)
	if player.is_on_ground and (player.is_blocking_high or player.is_blocking_low) and \
	   player.action_state != PlayerActionState.Attacking and _is_under_attack(player, opponent):
		player.action_state = PlayerActionState.Blocking
		player.frame_in_state += 1
		return

	if player.action_state == PlayerActionState.Blocking and \
	   (not (player.is_blocking_high or player.is_blocking_low) or not _is_under_attack(player, opponent)):
		player.action_state = PlayerActionState.Idle
		player.frame_in_state = 0

	player.frame_in_state += 1

	match player.action_state:
		PlayerActionState.Idle: _handle_idle(player, input)
		PlayerActionState.Hitstun: _handle_hitstun(player)
		PlayerActionState.Walking: _handle_walking(player, input)
		PlayerActionState.Jumping: _handle_jumping(player, input)
		PlayerActionState.Charging: _handle_charging(player, input)
		PlayerActionState.Attacking: _handle_attack(player, opponent)
		PlayerActionState.Running: _handle_running(player, input)
		PlayerActionState.RunStop: _handle_run_stop(player, input)
		PlayerActionState.DashingBack: _handle_dashing_back(player, input)
		PlayerActionState.DashingForward: _handle_dashing_forward(player, input)
		PlayerActionState.Crouching: _handle_crouching(player, input)
		PlayerActionState.KnockedDown: _handle_knocked_down(player, input)
		PlayerActionState.Wakeup: _handle_wakeup(player)
		PlayerActionState.Blocking: _handle_blocking(player, input)
		PlayerActionState.Parry: _handle_parry(player)
		PlayerActionState.Dizzy: _handle_dizzy(player)
		PlayerActionState.Taunt: _handle_taunt(player)
		PlayerActionState.ThrowTech: _handle_throw_tech(player)

static func _is_under_attack(player: PlayerState, opponent: PlayerState) -> bool:
	if opponent.action_state != PlayerActionState.Attacking: return false
	var dist = abs(player.x - opponent.x)
	return dist < FixedMath.to_fixed(350.0)

static func _try_attack(player: PlayerState, allowed_cancels: Array = []) -> bool:
	var move = CommandResolver.resolve_move(MoveRegistry.get_moves(), player, allowed_cancels)
	if move:
		var cost = 200 # Aumentado de 100 para 200 para evitar spam excessivo de golpes fracos
		if "MEDIUM" in move.name: cost = 250
		elif "STRONG" in move.name: cost = 400
		
		if player.current_attack_quality == "PERFECT":
			cost = int(cost * 0.5)
			
		var is_exhausted = player.exhaust_attack_frames > 0
		player.stamina_attack -= cost
		if player.stamina_attack <= 0:
			player.stamina_attack = 0
			player.exhaust_attack_frames = 120
			
		if is_exhausted:
			var penal_move = move.duplicate()
			penal_move.startup = int(penal_move.startup * 1.5)
			penal_move.active = int(max(penal_move.active * 0.5, 1))
			penal_move.recovery = int(penal_move.recovery * 1.5)
			player.current_move = penal_move
		else:
			player.current_move = move
			
		var old_chain = player.chain_combos
		_change_state(player, PlayerActionState.Attacking)
		if not allowed_cancels.is_empty():
			player.chain_combos = old_chain + 1
		return true
	return false

static func _handle_idle(player: PlayerState, input: PlayerInput) -> void:
	if player.current_punch_charge == 1 or player.current_kick_charge == 1:
		player.charging_button = "punch" if player.current_punch_charge == 1 else "kick"
		_change_state(player, PlayerActionState.Charging, true)
		return
		
	if _try_attack(player): return

	if _is_jumping(input) and player.exhaust_movement_frames <= 0:
		_start_jump(player, input)
		return

	if CommandDetector.dash_forward(player.input_buffer) and player.exhaust_movement_frames <= 0:
		player.stamina_movement -= 300
		if player.stamina_movement <= 0:
			player.stamina_movement = 0
			player.exhaust_movement_frames = 120
		_change_state(player, PlayerActionState.DashingForward)
		return

	if CommandDetector.dash_back(player.input_buffer) and player.exhaust_movement_frames <= 0:
		player.stamina_movement -= 300
		if player.stamina_movement <= 0:
			player.stamina_movement = 0
			player.exhaust_movement_frames = 120
		_change_state(player, PlayerActionState.DashingBack)
		return

	if _is_moving(input):
		_change_state(player, PlayerActionState.Walking)
		return

	if _is_crouching(input):
		_change_state(player, PlayerActionState.Crouching)

static func _handle_crouching(player: PlayerState, input: PlayerInput) -> void:
	if CommandDetector.tbag(player.input_buffer):
		_change_state(player, PlayerActionState.Taunt)
		return
		
	if player.current_punch_charge == 1 or player.current_kick_charge == 1:
		player.charging_button = "punch" if player.current_punch_charge == 1 else "kick"
		_change_state(player, PlayerActionState.Charging, true)
		return
		
	if _try_attack(player): return

	if not _is_crouching(input):
		_change_state(player, PlayerActionState.Idle)

static func _handle_hitstun(player: PlayerState) -> void:
	if player.frame_in_state >= player.hitstun_frames:
		_change_state(player, PlayerActionState.Idle)

static func _handle_blocking(player: PlayerState, input: PlayerInput) -> void:
	if player.frame_in_state >= player.guardstun_frames:
		_change_state(player, PlayerActionState.Idle)

static func _handle_dizzy(player: PlayerState) -> void:
	if player.frame_in_state >= player.stun_decay_timer:
		_change_state(player, PlayerActionState.Idle)

static func _handle_parry(player: PlayerState) -> void:
	if _try_attack(player): return
	
	# A animação de parry é extremamente curta. O jogador volta pra base quase no mesmo frame em que o hitstop do jogo acabar.
	if player.frame_in_state >= 3:
		_change_state(player, PlayerActionState.Idle)

static func _handle_walking(player: PlayerState, input: PlayerInput) -> void:
	if player.current_punch_charge == 1 or player.current_kick_charge == 1:
		player.charging_button = "punch" if player.current_punch_charge == 1 else "kick"
		_change_state(player, PlayerActionState.Charging, true)
		return
		
	if _try_attack(player): return

	if _is_jumping(input) and player.exhaust_movement_frames <= 0:
		_start_jump(player, input)
		return
	if not _is_moving(input):
		_change_state(player, PlayerActionState.Idle)
		return
	if _is_crouching(input):
		_change_state(player, PlayerActionState.Crouching)

static func _handle_charging(player: PlayerState, input: PlayerInput) -> void:
	if _try_attack(player): return
	
	# Se soltou e _try_attack falhou (provavelmente não bateu requisito), volta
	if (player.charging_button == "punch" and player.current_punch_charge == 0) or \
	   (player.charging_button == "kick" and player.current_kick_charge == 0):
		_change_state(player, PlayerActionState.Idle)
		return
		
	# Continua carregando e parado
	player.charge_frames += 1

static func _handle_jumping(player: PlayerState, input: PlayerInput) -> void:
	if _try_attack(player): return
	
	if player.is_on_ground:
		_change_state(player, PlayerActionState.Idle)
		return
	if _is_jumping(input):
		MovementSystem.apply_jump_sustain(player)
	else:
		player.jump_hold_frames = MovementSystem.MAX_JUMP_SUSTAIN_FRAMES()

static func _handle_running(player: PlayerState, input: PlayerInput) -> void:
	if _try_attack(player): return
	
	# Pode cancelar a corrida com pulo a qualquer momento
	if _is_jumping(input) and player.exhaust_movement_frames <= 0:
		_start_jump(player, input)
		return
	
	# Verifica se continua segurando pra frente
	var is_forward = false
	var dir = input.direction
	if dir in [Direction.Forward, Direction.DownForward]:
		is_forward = true
		
	if not is_forward:
		_change_state(player, PlayerActionState.RunStop)

static func _handle_run_stop(player: PlayerState, input: PlayerInput) -> void:
	# Pode cancelar o RunStop com pulo
	if _is_jumping(input) and player.exhaust_movement_frames <= 0:
		_start_jump(player, input)
		return
		
	# Recuperação da corrida concluída
	if player.frame_in_state >= player.run_stop_frames:
		_change_state(player, PlayerActionState.Idle)

static func _handle_dashing_back(player: PlayerState, input: PlayerInput) -> void:
	if _try_attack(player): return
	
	# Fase de Dash Ativa - Pode cancelar com pulo na metade inicial se desejar, ou deixar travado.
	# O usuário pediu foco em "ter um tempo de recover antes de poder se mover novamente",
	# o que sugere proibir o pulo durante a recuperação.
	var is_in_recovery = player.frame_in_state >= player.backdash_frames
	
	if not is_in_recovery and player.frame_in_state >= (player.backdash_frames / 2) and _is_jumping(input) and player.exhaust_movement_frames <= 0:
		_start_jump(player, input)
		return
		
	var total_frames = player.backdash_frames + player.backdash_recovery_frames
	if player.frame_in_state >= total_frames:
		_change_state(player, PlayerActionState.Idle)

static func _handle_dashing_forward(player: PlayerState, input: PlayerInput) -> void:
	if _try_attack(player): return
	
	# Fase de Dash Ativa - Pode cancelar com pulo
	var is_in_recovery = player.frame_in_state >= 12
	
	if not is_in_recovery and player.frame_in_state >= 6 and _is_jumping(input) and player.exhaust_movement_frames <= 0:
		_start_jump(player, input)
		return
		
	# Ao chegar no final do avanço ativo (frame 12), se o jogador estiver
	# segurando o direcional, cancela a recuperação do dash direto pra corrida contínua
	if player.frame_in_state == 12:
		var dir = input.direction
		if dir in [Direction.Forward, Direction.DownForward]:
			_change_state(player, PlayerActionState.Running)
			return
		
	var total_frames = 18 # 12 active + 6 recovery
	if player.frame_in_state >= total_frames:
		_change_state(player, PlayerActionState.Idle)

static func _handle_attack(player: PlayerState, opponent: PlayerState) -> void:
	if not player.current_move:
		_change_state(player, PlayerActionState.Idle)
		return
		
	var move = player.current_move
	var total_frames = move.startup + move.active + move.recovery
	
	if player.frame_in_state >= total_frames:
		player.active_hitboxes.clear() # Limpa as hitboxes
		player.current_move = null
		_change_state(player, PlayerActionState.Idle)
		return

	# Target Combo Cancel Logic
	if player.last_attack_hit and player.chain_combos < 2 and move.cancel_on_hit.size() > 0:
		if opponent.action_state == PlayerActionState.Hitstun and opponent.hitstun_frames > 0:
			if _try_attack(player, move.cancel_on_hit):
				return

	# Controla a injeção de Hitboxes com base nos Active Frames
	player.active_hitboxes.clear()
	
	if player.frame_in_state == move.startup:
		if move.spawn_projectile:
			player.spawn_projectile_request = move
			
	if player.frame_in_state >= move.startup and player.frame_in_state < (move.startup + move.active):
		# O ataque ainda não acertou ou tem hits multiplos permitidos (vamos simplificar que só bate uma vez por state)
		# Só gera a hitbox se a flag last_attack_hit for falsa
		if not player.last_attack_hit and not player.last_attack_blocked:
			player.is_attack_active = true
			for hb in move.hitboxes:
				var world_hb = Rect2i()
				world_hb.size = hb.size
				# O Y é simples pois é sempre negativo do chão pra cima
				world_hb.position.y = player.y + hb.position.y
				
				# X depende do facing
				if player.facing == 1:
					world_hb.position.x = player.x + hb.position.x
				else:
					# Se olhando para esquerda, o hitbox cresce para a esquerda a partir do offset
					world_hb.position.x = player.x - hb.position.x - hb.size.x
				
				player.active_hitboxes.append(world_hb)
		else:
			# Se já acertou o golpe, desativa pra evitar multihit infinito no mesmo ativo
			player.is_attack_active = false
	else:
		player.is_attack_active = false
		
static func trigger_clash(p1: PlayerState, p2: PlayerState) -> void:
	var p1_speed = abs(p1.velocity_x)
	var p2_speed = abs(p2.velocity_x)
	
	var base_frames = 60
	var speed_diff = p1_speed - p2_speed
	
	# Usando fixed math logic:
	# Se um está 2.0 (2000) mais rápido que o outro, ele ganha uma vantagem imensa.
	var frame_adj = int(FixedMath.to_float(speed_diff) * 10.0)
	
	# Quem estava mais rápido (diff positivo para p1) terá o knockdown reduzido
	p1.knockdown_frames = clamp(base_frames - frame_adj, 20, 100)
	p2.knockdown_frames = clamp(base_frames + frame_adj, 20, 100)
	
	p1.wakeup_frames = 20
	p2.wakeup_frames = 20
	
	# Lança eles para o ar para trás
	p1.velocity_y = FixedMath.to_fixed(-6.0)
	p2.velocity_y = FixedMath.to_fixed(-6.0)
	p1.is_on_ground = false
	p2.is_on_ground = false
	
	p1.velocity_x = FixedMath.to_fixed(-4.0) if p1.facing == 1 else FixedMath.to_fixed(4.0)
	p2.velocity_x = FixedMath.to_fixed(-4.0) if p2.facing == 1 else FixedMath.to_fixed(4.0)
	
	_change_state(p1, PlayerActionState.KnockedDown)
	_change_state(p2, PlayerActionState.KnockedDown)

static func _handle_knocked_down(player: PlayerState, input: PlayerInput) -> void:
	if not player.is_on_ground:
		player.frame_in_state -= 1 # Pausa a contagem de frames enquanto cai
		return
	
	# Wakeup Rápido - reduz em 50% o tempo no chão
	if not player.quick_stand and player.frame_in_state > 5:
		# Uma simplificação: se der um input para trás ou para baixo, conta como wakeup rápido
		if input.direction in [Direction.Down, Direction.DownBack, Direction.Back]:
			player.quick_stand = true
			player.knockdown_frames = int(player.knockdown_frames * 0.5)
			
	if player.frame_in_state >= player.knockdown_frames:
		_change_state(player, PlayerActionState.Wakeup)

static func _handle_wakeup(player: PlayerState) -> void:
	if _try_attack(player): return
	
	if player.frame_in_state >= player.wakeup_frames:
		if player.wakeup_into_dizzy:
			player.wakeup_into_dizzy = false
			_change_state(player, PlayerActionState.Dizzy)
			player.stun_decay_timer = 180
			player.combo_count = 0
		else:
			_change_state(player, PlayerActionState.Idle)

static func _update_block_intent(player: PlayerState) -> void:
	var input = player.last_input
	if not input: return
	var dir = input.direction
	var is_back = (player.facing == 1 and dir == Direction.Back) or (player.facing == -1 and dir == Direction.Forward)
	var is_down_back = (player.facing == 1 and dir == Direction.DownBack) or (player.facing == -1 and dir == Direction.DownForward)
	player.is_blocking_high = is_back
	player.is_blocking_low = is_down_back

static func _is_moving(input: PlayerInput) -> bool:
	return input.direction in [Direction.Forward, Direction.Back, Direction.DownForward, Direction.DownBack]

static func _is_jumping(input: PlayerInput) -> bool:
	return input.direction in [Direction.Up, Direction.UpForward, Direction.UpBack]

static func _is_crouching(input: PlayerInput) -> bool:
	return input.direction in [Direction.Down, Direction.DownForward, Direction.DownBack]

static func _start_jump(player: PlayerState, input: PlayerInput) -> void:
	if player.exhaust_movement_frames > 0: return

	player.stamina_movement -= 200
	if player.stamina_movement <= 0:
		player.stamina_movement = 0
		player.exhaust_movement_frames = 120
		
	_change_state(player, PlayerActionState.Jumping)
	# Se estiver segurando para cima, pulo alto. Se apenas tocou, pulo baixo.
	# Na prática, como o update roda a cada frame, podemos checar isso.
	MovementSystem.apply_jump(player, input, _is_jumping(input))

static func _change_state(player: PlayerState, new_state: int, keep_charge: bool = false) -> void:
	player.action_state = new_state
	player.frame_in_state = 0
	player.active_hitboxes = []
	player.is_attack_active = false
	player.last_attack_hit = false
	player.last_attack_blocked = false
	player.is_wall_bouncing = false
	player.quick_stand = false
	if new_state == PlayerActionState.Idle:
		player.chain_combos = 0
	if not keep_charge and new_state != PlayerActionState.Charging:
		player.charge_frames = 0
		player.charging_button = ""

static func _handle_taunt(player: PlayerState) -> void:
	# T-Bag (Taunt) dura 30 frames
	if player.frame_in_state < 30:
		# Recuperação sutil de stamina durante o T-Bag para recompensar a audácia
		player.stamina_movement = int(min(player.stamina_movement + 5, 1000))
		player.stamina_attack = int(min(player.stamina_attack + 5, 1000))
		player.stamina_defense = int(min(player.stamina_defense + 5, 1000))
	else:
		_change_state(player, PlayerActionState.Idle)

static func _handle_throw_tech(player: PlayerState) -> void:
	# Tech animation and recovery lasts 20 frames before they can act again
	if player.frame_in_state >= 20:
		_change_state(player, PlayerActionState.Idle)
