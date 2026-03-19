class_name CollisionSystem
# Atuadores estáticos de colisão.

## Sistema responsável por detectar e processar colisões de combate.

enum DefenseType { None, Block, PerfectBlock, Parry }

static func intersects(a: Rect2i, b: Rect2i) -> bool:
	return a.intersects(b)

static func evaluate_defense(defender: PlayerState, attacker_x: int, attack_level: String) -> int:
	if not defender.last_input: return DefenseType.None
	
	var input_dir = defender.last_input.direction
	
	var attacker_is_behind = false
	if defender.facing == 1 and attacker_x < defender.x:
		attacker_is_behind = true
	elif defender.facing == -1 and attacker_x > defender.x:
		attacker_is_behind = true
	
	var d_fwd = Direction.Back if attacker_is_behind else Direction.Forward
	var d_upfwd = Direction.UpBack if attacker_is_behind else Direction.UpForward
	var d_dnfwd = Direction.DownBack if attacker_is_behind else Direction.DownForward
	var d_back = Direction.Forward if attacker_is_behind else Direction.Back
	var d_upback = Direction.UpForward if attacker_is_behind else Direction.UpBack
	var d_dnback = Direction.DownForward if attacker_is_behind else Direction.DownBack
	
	var parry_dirs = []
	var perf_dirs = []
	
	if attack_level == "OVERHEAD":
		parry_dirs = [d_fwd, d_upfwd]
		perf_dirs = [d_back, d_upback]
	elif attack_level == "LOW":
		parry_dirs = [d_dnfwd]
		perf_dirs = [d_dnback]
	else: # HIGH or MID
		parry_dirs = [d_fwd, d_dnfwd, d_upfwd]
		perf_dirs = [d_back, d_dnback, d_upback]
		
	var parry_window = 7
	var perfect_block_window = 7
	
	if defender.input_buffer.check_just_pressed(parry_dirs, parry_window):
		return DefenseType.Parry
		
	if defender.input_buffer.check_just_pressed(perf_dirs, perfect_block_window):
		return DefenseType.PerfectBlock
		
	# Bloco Normal segurando o botão
	var is_blocking_high = input_dir in [d_back, d_upback]
	var is_blocking_low = input_dir == d_dnback
	
	var is_valid_block = false
	if attack_level == "OVERHEAD":
		is_valid_block = is_blocking_high
	elif attack_level == "LOW":
		is_valid_block = is_blocking_low
	else:
		is_valid_block = is_blocking_high or is_blocking_low
		
	if is_valid_block and defender.action_state in [PlayerActionState.Blocking, PlayerActionState.Idle, PlayerActionState.Walking, PlayerActionState.Crouching]:
		return DefenseType.Block
	
	return DefenseType.None

static func resolve(state: GameState) -> void:
	_resolve_projectiles(state)
	
	var p1: PlayerState = state.players[0]
	var p2: PlayerState = state.players[1]

	_resolve_hitboxes(p1.active_hitboxes, p2, p1, state)
	_resolve_hitboxes(p2.active_hitboxes, p1, p2, state)

static func _resolve_hitboxes(hitboxes: Array[Rect2i], defender: PlayerState, attacker: PlayerState, state: GameState) -> void:
	# Portado da lógica original de detecção de hit/block
	# Nota: A lógica de 'hitbox.has_hit' e outros metadados precisariam estar num objeto wrapper ou similar 
	# Para este POC simplificado, focamos na estrutura.
	for hitbox in hitboxes:
		if intersects(hitbox, defender.hurtbox):
			if attacker.current_move and attacker.current_move.is_throw:
				var grabbable_states = [PlayerActionState.Idle, PlayerActionState.Walking, PlayerActionState.Crouching, PlayerActionState.Blocking, PlayerActionState.RunStop, PlayerActionState.Parry]
				if defender.action_state in grabbable_states:
					var is_teching = false
					if defender.current_move and defender.current_move.is_throw:
						is_teching = true
					else:
						var tech_win = min(defender.input_buffer.history.size(), 7)
						for i in range(tech_win):
							var inp = defender.input_buffer.history[i].input
							if inp.punch and inp.kick:
								is_teching = true
								break
					
					if is_teching:
						PlayerStateMachine._change_state(defender, PlayerActionState.ThrowTech)
						PlayerStateMachine._change_state(attacker, PlayerActionState.ThrowTech)
						state.hitstop_frames = 15
						defender.frame_in_state = 0
						attacker.frame_in_state = 0
						
						# Empurra os dois de forma igual
						var push = FixedMath.to_fixed(8.0)
						attacker.velocity_x = -push if attacker.facing == 1 else push
						defender.velocity_x = push if attacker.facing == 1 else -push
						break # Throw tech realizado com sucesso
						
					PlayerStateMachine._change_state(defender, PlayerActionState.KnockedDown)
					defender.health -= attacker.current_move.damage
					state.hitstop_frames = 15
					defender.velocity_y = FixedMath.to_fixed(-12.0)
					
					var is_back_throw = attacker.current_move.name.begins_with("BACKTHROW")
					var throw_dir = -1 if is_back_throw else 1
					var pforce = FixedMath.to_fixed(10.0) # Aumentado conforme solicitado
					
					defender.velocity_x = (pforce * throw_dir) if attacker.facing == 1 else (-pforce * throw_dir)
					defender.jump_velocity_x = defender.velocity_x # Permite o lançamento horizontal no ar
					
					if is_back_throw:
						# Teleporta o defensor sutilmente pras costas do atacante pra evitar ser bloqueado pela Pushbox dele
						var push_offset = FixedMath.to_fixed(100.0) 
						if attacker.facing == 1:
							defender.x = attacker.x - push_offset
						else:
							defender.x = attacker.x + push_offset
						# Atualiza a caixa fisica imediatamente
						defender.pushbox.position.x = defender.x
						
					defender.is_on_ground = false
					defender.hitstun_frames = 30
					defender.knockdown_frames = 40
					
					attacker.last_attack_hit = true
					break # Throw hit com sucesso
				else:
					continue # Throw whiffed em alvo aéreo ou atacando
					
			# Avalia intenção e viabilidade da defesa contra a altura do ataque
			var level = attacker.current_move.attack_level if attacker.current_move else "HIGH"
			var defense = evaluate_defense(defender, attacker.x, level)
			
			if defense == DefenseType.Block:
				var cost = 100
				if attacker.current_attack_strength == "MEDIUM": cost = 250
				elif attacker.current_attack_strength == "STRONG": cost = 400
				
				if attacker.current_attack_quality == "PERFECT":
					cost = int(cost * 2.0)
					
				if attacker.current_move and attacker.current_move.name.begins_with("RUN_"):
					cost = int(cost * 1.5) # Running attacks drain more defense stamina
				
				if defender.stamina_defense - cost <= 0:
					defender.stamina_defense = 0
					defender.exhaust_defense_frames = 120
					defender.guard_broken_modifier = true
					defense = DefenseType.None # Quebra a Guarda (Força a ir pro Normal Hit)
				else:
					defender.stamina_defense -= cost
					
			if defense == DefenseType.Parry:
				# Parry (Aparar)
				state.hitstop_frames = 20
				attacker.last_attack_blocked = true
				PlayerStateMachine._change_state(defender, PlayerActionState.Parry)
				
				var push_force = FixedMath.to_fixed(0.5)
				attacker.velocity_x = -push_force if attacker.facing == 1 else push_force
				defender.velocity_x = push_force if attacker.facing == 1 else -push_force
				
			elif defense == DefenseType.PerfectBlock or defense == DefenseType.Block:
				var push_mod = 1.0
				if attacker.current_attack_strength == "MEDIUM": push_mod = 1.8
				elif attacker.current_attack_strength == "STRONG": push_mod = 3.0
				
				if defense == DefenseType.PerfectBlock:
					# Perfect Block (Just Defend)
					defender.health -= 0
					defender.is_perfect_block = true
					state.hitstop_frames = 15
					
					PlayerStateMachine._change_state(defender, PlayerActionState.Blocking)
					defender.guardstun_frames = 6 # Recupera super rapido
					_apply_frame_advantage(attacker, defender, defender.guardstun_frames)
				else:
					# Normal Block
					var chip_dmg = 2
					if attacker.current_move and attacker.current_move.name.begins_with("RUN_"):
						chip_dmg = 8 # Running attacks cause high chip damage
					
					defender.health -= chip_dmg # Dano na defesa (Chip)
					defender.is_perfect_block = false
					state.hitstop_frames = 10
					
					PlayerStateMachine._change_state(defender, PlayerActionState.Blocking)
					defender.guardstun_frames = 18 # Fica travado defendendo
					_apply_frame_advantage(attacker, defender, defender.guardstun_frames)
					
				attacker.last_attack_blocked = true
				
				var push_force = FixedMath.to_fixed(1.5 * push_mod)
				_apply_pushback(attacker, defender, push_force)
				
			else:
				# Normal Hit
				var quality = attacker.current_attack_quality
				var dmg_mod = 1.0
				var stun_mod = 0
				
				if quality == "PERFECT":
					dmg_mod = 1.2
					stun_mod = 4
				elif quality == "GLANCING":
					dmg_mod = 0.8
					stun_mod = -2
					
				var stun_dmg = 100
				if attacker.current_attack_strength == "MEDIUM": stun_dmg = 250
				elif attacker.current_attack_strength == "STRONG": stun_dmg = 400
				
				# Aplica Dano de Stun
				defender.stun_meter += stun_dmg
				defender.stun_decay_timer = 60 # 1 segundo (mudado de 180 para ser mais ágil e visível na UI)
				
				if defender.stun_meter >= 1000:
					defender.stun_meter = 0
					PlayerStateMachine._change_state(defender, PlayerActionState.Dizzy)
					# Usa o stun_decay_timer como timer do Dizzy (3 segundos)
					defender.stun_decay_timer = 180
					defender.combo_count = 0 # Reseta combo
				else:
					# Sweep Mechanic: Low Forte derruba incondicionalmente
					if attacker.current_move.attack_level == "LOW" and attacker.current_attack_strength == "STRONG":
						PlayerStateMachine._change_state(defender, PlayerActionState.KnockedDown)
						defender.velocity_y = FixedMath.to_fixed(-12.0) # Joga pra cima
						defender.is_on_ground = false
						defender.hitstun_frames = 40 # Tempo de animação no ar caindo
						defender.knockdown_frames = 60 # Tempo extra deitado
					else:
						# Aplica Hitstun Normal
						PlayerStateMachine._change_state(defender, PlayerActionState.Hitstun)
						
						var base_stun = 20 + stun_mod
						if defender.guard_broken_modifier:
							base_stun = int(base_stun * 1.5)
							defender.guard_broken_modifier = false # Consome a quebra no impacto
							
						defender.hitstun_frames = base_stun
						
					defender.combo_count += 1
					defender.is_wall_bouncing = attacker.current_move.wall_bounce
					_apply_frame_advantage(attacker, defender, defender.hitstun_frames)
				
				# Scaling de Combo (Dano reduz a cada hit, minimo 20%)
				var combo_scaling = max(1.0 - (defender.combo_count - 1) * 0.2, 0.2)
				var base_dmg = float(attacker.current_move.damage)
				var final_dmg = int(base_dmg * dmg_mod * combo_scaling)
				defender.health -= final_dmg
				
				state.hitstop_frames = 12
				attacker.last_attack_hit = true
				
				# Pushback dinâmico (afasta os lutadores dependendo da força)
				var push_mod = 1.0
				if attacker.current_attack_strength == "MEDIUM": push_mod = 2.5
				elif attacker.current_attack_strength == "STRONG": push_mod = 4.0
				
				var push_force = FixedMath.to_fixed(1.0 * push_mod)
				_apply_pushback(attacker, defender, push_force)
				
				if not defender.is_on_ground:
					defender.jump_velocity_x = defender.velocity_x
			
			break

static func _apply_frame_advantage(attacker: PlayerState, defender: PlayerState, defender_stun: int) -> void:
	if not attacker.current_move: return
	
	var active_remaining = max(attacker.current_move.active - attacker.frame_in_state, 0)
	var attacker_total_recovery = active_remaining + attacker.current_move.recovery
	
	var adv = defender_stun - attacker_total_recovery
	
	attacker.frame_advantage = adv
	defender.frame_advantage = -adv

static func _resolve_projectiles(state: GameState) -> void:
	for proj in state.projectiles:
		if not proj.active: continue
		
		var p_rect = Rect2i()
		p_rect.size = proj.active_hitbox.size
		p_rect.position.x = proj.x + proj.active_hitbox.position.x
		p_rect.position.y = proj.y + proj.active_hitbox.position.y
		
		# O ID do defensor é o inverso do dono
		var defender_id = 1 if proj.owner_id == 0 else 0
		var defender = state.players[defender_id]
		
		if intersects(p_rect, defender.hurtbox):
			_apply_projectile_hit(proj, defender, state)
			proj.active = false

static func _apply_projectile_hit(proj: ProjectileState, defender: PlayerState, state: GameState) -> void:
	var defense = evaluate_defense(defender, proj.x, "MID")
	
	if defense == DefenseType.Block:
		defender.stamina_defense -= 100
		if defender.stamina_defense <= 0:
			defender.stamina_defense = 0
			defender.exhaust_defense_frames = 120
			defender.guard_broken_modifier = true
			defense = DefenseType.None
			
	if defense == DefenseType.Parry:
		state.hitstop_frames = 15
		PlayerStateMachine._change_state(defender, PlayerActionState.Parry)
	elif defense == DefenseType.PerfectBlock or defense == DefenseType.Block:
		if defense == DefenseType.PerfectBlock:
			defender.health -= 0
			state.hitstop_frames = 10
			PlayerStateMachine._change_state(defender, PlayerActionState.Blocking)
			defender.guardstun_frames = 6
		else:
			defender.health -= 15 # Chip damage
			state.hitstop_frames = 10
			PlayerStateMachine._change_state(defender, PlayerActionState.Blocking)
			defender.guardstun_frames = proj.blockstun
			
		var push_force = FixedMath.to_fixed(1.0)
		defender.velocity_x = push_force if proj.facing == 1 else -push_force
		
		defender.frame_advantage = -defender.guardstun_frames
	else:
		# Hit
		defender.health -= proj.damage
		state.hitstop_frames = proj.hitstop
		PlayerStateMachine._change_state(defender, PlayerActionState.Hitstun)
		defender.hitstun_frames = proj.hitstun
		defender.stun_meter += proj.stun_damage
		defender.stun_decay_timer = 60
		
		var push_force = FixedMath.to_fixed(1.5)
		defender.velocity_x = push_force if proj.facing == 1 else -push_force
		
		if defender.stun_meter >= 1000:
			defender.stun_meter = 0
			PlayerStateMachine._change_state(defender, PlayerActionState.Dizzy)
			defender.stun_decay_timer = 180
			defender.combo_count = 0
			
		defender.frame_advantage = -defender.hitstun_frames

static func _apply_pushback(attacker: PlayerState, defender: PlayerState, base_push: int) -> void:
	var def_push = base_push if attacker.facing == 1 else -base_push
	var att_push = -base_push if attacker.facing == 1 else base_push
	
	# Checa se o defender não pode andar para trás (Corner Pushback)
	var left_wall = FixedMath.to_fixed(70.0) # pouca margem da parede lógica
	var right_wall = FixedMath.to_fixed(1210.0)
	
	var is_cornered = false
	if defender.x <= left_wall and def_push < 0:
		is_cornered = true
	elif defender.x >= right_wall and def_push > 0:
		is_cornered = true
		
	if is_cornered:
		# Transfere fisicamente o empurrão do defensor para o atacante
		att_push += (-def_push)
		def_push = 0
		
	attacker.velocity_x = att_push
	defender.velocity_x = def_push
