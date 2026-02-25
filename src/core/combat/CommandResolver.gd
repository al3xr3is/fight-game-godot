class_name CommandResolver
# Resolvedor estático de comandos.

## Resolve qual movimento deve ser executado baseado no buffer de inputs.

static func resolve_move(moves: Array[MoveDefinition], player: PlayerState, allowed_cancels: Array = []) -> MoveDefinition:
	# Ordena por prioridade (maior primeiro)
	var sorted_moves = moves.duplicate()
	sorted_moves.sort_custom(func(a, b): return a.priority > b.priority)

	for move in sorted_moves:
		if not allowed_cancels.is_empty():
			var is_allowed = false
			for c in allowed_cancels:
				if c in move.name:
					is_allowed = true
					break
			if not is_allowed:
				continue
				
		if _check_command(move.name, player):
			return move

	return null

static func _check_command(move_name: String, player: PlayerState) -> bool:
	var buffer = player.input_buffer
	if not buffer: return false
	
	# TODO: Especiais serão adaptados depois
	match move_name:
		"HADOUKEN": return CommandDetector.hadouken(buffer)
		"TATSUMAKI": return CommandDetector.tatsumaki_senpuukyaku(buffer)
	
	var punch_hold = CommandDetector.punch(buffer)
	var kick_hold = CommandDetector.kick(buffer)
	
	if punch_hold == 0 and kick_hold == 0:
		return false
		
	var desired_strength = ""
	var is_punch = false
	var is_kick = false
	
	var quality = "NORMAL"
	var charge_val = punch_hold if punch_hold > 0 else kick_hold
	
	if punch_hold > 0:
		is_punch = true
		if punch_hold > 15: desired_strength = "STRONG"
		elif punch_hold >= 8: desired_strength = "MEDIUM"
		else: desired_strength = "LIGHT"
	elif kick_hold > 0:
		is_kick = true
		if kick_hold > 15: desired_strength = "STRONG"
		elif kick_hold >= 8: desired_strength = "MEDIUM"
		else: desired_strength = "LIGHT"
		
	# Avalia a Janela Perfeita
	match desired_strength:
		"LIGHT":
			if charge_val >= 3 and charge_val <= 5: quality = "PERFECT"
			elif charge_val <= 2 or charge_val == 7: quality = "GLANCING"
		"MEDIUM":
			if charge_val >= 10 and charge_val <= 14: quality = "PERFECT"
			elif charge_val <= 9 or charge_val >= 15: quality = "GLANCING"
		"STRONG":
			if charge_val >= 20 and charge_val <= 26: quality = "PERFECT"
			elif charge_val <= 18 or charge_val >= 30: quality = "GLANCING"
		
	var desired_state = "STAND"
	if player.action_state == PlayerActionState.Crouching: desired_state = "CROUCH"
	elif player.action_state == PlayerActionState.Jumping: desired_state = "JUMP"
	elif player.action_state == PlayerActionState.Running: desired_state = "RUN"
	elif player.action_state == PlayerActionState.DashingForward: desired_state = "DASHFWD"
	elif player.action_state == PlayerActionState.DashingBack: desired_state = "DASHBCK"
	elif player.action_state == PlayerActionState.Wakeup: desired_state = "WAKEUP"
	elif player.action_state == PlayerActionState.Parry: desired_state = "PARRY"
	
	var parts = move_name.split("_")
	if parts.size() < 3: return false
	
	var move_state = parts[0]
	var move_type = parts[1]
	var move_strength = parts[2]
	
	if move_state != desired_state:
		# Fallback para STAND se não houver movimento específico
		if desired_state in ["RUN", "DASHFWD", "DASHBCK", "WAKEUP", "PARRY"] and move_state == "STAND":
			pass
		else:
			return false
			
	if (is_punch and move_type == "PUNCH") or (is_kick and move_type == "KICK"):
		if desired_strength == move_strength:
			# Guarda o metadado no player para uso no Hit/HUD
			player.current_attack_strength = desired_strength
			player.current_attack_quality = quality
			return true
	
	return false
