class_name CollisionSystem
# Atuadores estáticos de colisão.

## Sistema responsável por detectar e processar colisões de combate.

enum DefenseType { None, Block, PerfectBlock, Parry }

static func intersects(a: Rect2i, b: Rect2i) -> bool:
	return a.intersects(b)

static func evaluate_defense(defender: PlayerState, attack_level: String) -> int:
	if not defender.last_input: return DefenseType.None
	
	var input_dir = defender.last_input.direction
	
	# Determinar direções relativas ao facing
	var fwd = Direction.Forward if defender.facing == 1 else Direction.Back
	var dfwd = Direction.DownForward if defender.facing == 1 else Direction.DownBack
	var ufwd = Direction.UpForward if defender.facing == 1 else Direction.UpBack
	
	var back = Direction.Back if defender.facing == 1 else Direction.Forward
	var dback = Direction.DownBack if defender.facing == 1 else Direction.DownForward
	var uback = Direction.UpBack if defender.facing == 1 else Direction.UpForward
	
	# Listas válidas baseadas no tipo de ataque
	var parry_dirs = []
	var perf_dirs = []
	
	if attack_level == "OVERHEAD":
		parry_dirs = [fwd, ufwd]
		perf_dirs = [back, uback]
	elif attack_level == "LOW":
		parry_dirs = [dfwd]
		perf_dirs = [dback]
	else: # HIGH or MID
		parry_dirs = [fwd, dfwd, ufwd]
		perf_dirs = [back, dback, uback]
		
	var parry_window = 7
	var perfect_block_window = 7
	
	if defender.input_buffer.check_just_pressed(parry_dirs, parry_window):
		return DefenseType.Parry
		
	if defender.input_buffer.check_just_pressed(perf_dirs, perfect_block_window):
		return DefenseType.PerfectBlock
		
	# Bloco Normal segurando o botão
	var is_blocking_high = input_dir in [back, uback]
	var is_blocking_low = input_dir == dback
	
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
			# Avalia intenção e viabilidade da defesa contra a altura do ataque
			var level = attacker.current_move.attack_level if attacker.current_move else "HIGH"
			var defense = evaluate_defense(defender, level)
			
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
				attacker.velocity_x = -push_force if attacker.facing == 1 else push_force
				defender.velocity_x = push_force if attacker.facing == 1 else -push_force
				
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
				defender.stun_decay_timer = 180 # 3 segundos antes de começar a curar
				
				if defender.stun_meter >= 1000:
					defender.stun_meter = 0
					PlayerStateMachine._change_state(defender, PlayerActionState.Dizzy)
					# Usa o stun_decay_timer como timer do Dizzy
					defender.stun_decay_timer = 180
					defender.combo_count = 0 # Reseta combo
				else:
					# Aplica Hitstun Normal
					PlayerStateMachine._change_state(defender, PlayerActionState.Hitstun)
					
					var base_stun = 20 + stun_mod
					if defender.guard_broken_modifier:
						base_stun = int(base_stun * 1.5)
						defender.guard_broken_modifier = false # Consome a quebra no impacto
						
					defender.hitstun_frames = base_stun
					defender.combo_count += 1
					_apply_frame_advantage(attacker, defender, defender.hitstun_frames)
				
				# Scaling de Combo (Dano reduz a cada hit, minimo 20%)
				var combo_scaling = max(1.0 - (defender.combo_count - 1) * 0.2, 0.2)
				var final_dmg = int(15.0 * dmg_mod * combo_scaling)
				defender.health -= final_dmg
				
				state.hitstop_frames = 12
				attacker.last_attack_hit = true
				
				# Pushback dinâmico (afasta os lutadores dependendo da força)
				var push_mod = 1.0
				if attacker.current_attack_strength == "MEDIUM": push_mod = 2.5
				elif attacker.current_attack_strength == "STRONG": push_mod = 4.0
				
				var push_force = FixedMath.to_fixed(1.0 * push_mod)
				attacker.velocity_x = -push_force if attacker.facing == 1 else push_force
				defender.velocity_x = push_force if attacker.facing == 1 else -push_force
			
			break

static func _apply_frame_advantage(attacker: PlayerState, defender: PlayerState, defender_stun: int) -> void:
	if not attacker.current_move: return
	
	var active_remaining = max(attacker.current_move.active - attacker.frame_in_state, 0)
	var attacker_total_recovery = active_remaining + attacker.current_move.recovery
	
	var adv = defender_stun - attacker_total_recovery
	
	attacker.frame_advantage = adv
	defender.frame_advantage = -adv
