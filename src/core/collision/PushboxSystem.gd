class_name PushboxSystem
# Sistema estático de empurrão entre jogadores.

static func resolve(state: GameState) -> void:
	var p1: PlayerState = state.players[0]
	var p2: PlayerState = state.players[1]

	if not p1.pushbox.intersects(p2.pushbox):
		return

	# Diferença de altura absoluta (Fixed-point)
	var height_diff = abs(p1.y - p2.y)

	# Se a diferença de altura for maior ou igual a 80, permitimos o "cross-up"
	if height_diff > FixedMath.to_fixed(80.0):
		return

	# Calcula a sobreposição horizontal (Lógica simplificada p1 esquerda, p2 direita)
	var p1_right = p1.pushbox.position.x + p1.pushbox.size.x
	var overlap = p1_right - p2.pushbox.position.x
	
	# Divide o afastamento igualmente
	var half = overlap / 2

	# Clash Detection
	var p1_advancing = _is_advancing(p1)
	var p2_advancing = _is_advancing(p2)
	
	if p1_advancing and p2_advancing:
		# Dispara a dinâmica de Knockdown pra ambos (Clash)
		PlayerStateMachine.trigger_clash(p1, p2)
		return # Ao disparar o trigger, a física arremessa eles para trás, anulando a sobreposição
		
	# Lógica do Encontrão (Tackle)
	if p1_advancing and not p2_advancing:
		_apply_tackle(p1, p2, state)
		return
	elif p2_advancing and not p1_advancing:
		_apply_tackle(p2, p1, state)
		return

	p1.x -= half
	p2.x += half

	# Atualiza a posição da caixa
	p1.pushbox.position.x = p1.x
	p2.pushbox.position.x = p2.x

static func _is_advancing(p: PlayerState) -> bool:
	if p.action_state in [PlayerActionState.Running, PlayerActionState.DashingForward]:
		return true
	if p.action_state == PlayerActionState.Jumping and p.velocity_x != 0:
		# Verifica se o pulo é pra frente
		var is_fwd = (p.facing == 1 and p.velocity_x > 0) or (p.facing == -1 and p.velocity_x < 0)
		return is_fwd
	return false

static func _apply_tackle(attacker: PlayerState, defender: PlayerState, state: GameState) -> void:
	if not defender.is_on_ground: return # So tackle se estiver no chao
	
	var defense = CollisionSystem.evaluate_defense(defender, attacker.x, "MID")
	var push_force = FixedMath.to_fixed(10.0) # Aumentado de 3.0 para 10.0 pra jogar bem mais longe
	
	if defense == CollisionSystem.DefenseType.Parry:
		# Defensor fez Parry no encontrão
		state.hitstop_frames = 15
		PlayerStateMachine._change_state(defender, PlayerActionState.Parry)
		
		# Atacante toma stun pesado
		PlayerStateMachine._change_state(attacker, PlayerActionState.Hitstun)
		attacker.hitstun_frames = 20
		attacker.velocity_x = -FixedMath.to_fixed(1.0) if attacker.facing == 1 else FixedMath.to_fixed(1.0)
		
	elif defense == CollisionSystem.DefenseType.PerfectBlock:
		# Perfect Block no encontrão
		state.hitstop_frames = 10
		defender.is_perfect_block = true
		PlayerStateMachine._change_state(defender, PlayerActionState.Blocking)
		defender.guardstun_frames = 5
		
		PlayerStateMachine._change_state(attacker, PlayerActionState.Hitstun)
		attacker.hitstun_frames = 10
		attacker.velocity_x = -FixedMath.to_fixed(2.0) if attacker.facing == 1 else FixedMath.to_fixed(2.0)
		
	elif defense == CollisionSystem.DefenseType.Block:
		# Bloqueio normal
		state.hitstop_frames = 5
		defender.is_perfect_block = false
		PlayerStateMachine._change_state(defender, PlayerActionState.Blocking)
		defender.guardstun_frames = 12
		
		# Empurra o defensor pra tras
		defender.velocity_x = push_force if attacker.facing == 1 else -push_force
		attacker.velocity_x = -FixedMath.to_fixed(1.0) if attacker.facing == 1 else FixedMath.to_fixed(1.0)
		
	else:
		# Acertou em cheio: Knockdown
		state.hitstop_frames = 8
		defender.health -= 5 # Dano simbolico do encontrão
		
		defender.knockdown_frames = 40
		defender.wakeup_frames = 20
		defender.velocity_y = FixedMath.to_fixed(-4.0)
		defender.is_on_ground = false
		defender.velocity_x = push_force if attacker.facing == 1 else -push_force
		defender.jump_velocity_x = defender.velocity_x
		
		PlayerStateMachine._change_state(defender, PlayerActionState.KnockedDown)
		
		# Atacante sofre um ligeirissimo recoil e para de correr
		attacker.velocity_x = -FixedMath.to_fixed(1.0) if attacker.facing == 1 else FixedMath.to_fixed(1.0)
		PlayerStateMachine._change_state(attacker, PlayerActionState.RunStop)
