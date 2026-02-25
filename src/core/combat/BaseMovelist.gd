class_name BaseMovelist

## Classe utilitária que gera a lista universal de golpes básicos de luta.
## Utiliza matemática de ponto fixo para as hitboxes e frame data.

static func get_base_moves() -> Array[MoveDefinition]:
	var moves: Array[MoveDefinition] = []
	
	# Stand Moves (Padrão)
	moves.append(_create_move("STAND_PUNCH_LIGHT", 1, 3, 2, 8, 8, 12, Rect2i(20, -80, 60, 20), "HIGH"))
	moves.append(_create_move("STAND_PUNCH_MEDIUM", 2, 6, 3, 14, 15, 18, Rect2i(20, -80, 75, 25), "HIGH"))
	moves.append(_create_move("STAND_PUNCH_STRONG", 3, 10, 4, 22, 25, 24, Rect2i(20, -80, 90, 30), "OVERHEAD", true))
	
	moves.append(_create_move("STAND_KICK_LIGHT", 1, 4, 2, 12, 10, 14, Rect2i(15, -30, 70, 30), "MID"))
	moves.append(_create_move("STAND_KICK_MEDIUM", 2, 7, 3, 18, 18, 20, Rect2i(15, -30, 85, 35), "MID"))
	moves.append(_create_move("STAND_KICK_STRONG", 3, 12, 5, 28, 30, 26, Rect2i(15, -30, 100, 40), "OVERHEAD", true))

	# Crouch Moves (Abaixado: hitboxes mais baixos, attack level mid/low)
	moves.append(_create_move("CROUCH_PUNCH_LIGHT", 1, 4, 2, 7, 6, 10, Rect2i(20, -40, 50, 20), "LOW"))
	moves.append(_create_move("CROUCH_PUNCH_MEDIUM", 2, 7, 3, 15, 12, 16, Rect2i(20, -40, 65, 25), "LOW"))
	moves.append(_create_move("CROUCH_PUNCH_STRONG", 3, 11, 4, 24, 22, 22, Rect2i(20, -40, 80, 30), "LOW")) # Uppercut example
	
	moves.append(_create_move("CROUCH_KICK_LIGHT", 1, 5, 2, 10, 8, 12, Rect2i(20, -15, 60, 20), "LOW"))
	moves.append(_create_move("CROUCH_KICK_MEDIUM", 2, 8, 3, 16, 16, 18, Rect2i(20, -15, 75, 25), "LOW"))
	moves.append(_create_move("CROUCH_KICK_STRONG", 3, 14, 5, 26, 28, 24, Rect2i(20, -15, 90, 30), "LOW")) # Sweep (Rasteira)

	# Jump Moves (No ar: hitboxes adaptadas, anguladas para baixo para acertar chão)
	moves.append(_create_move("JUMP_PUNCH_LIGHT", 1, 3, 4, 6, 7, 10, Rect2i(20, -30, 50, 50), "OVERHEAD"))
	moves.append(_create_move("JUMP_PUNCH_MEDIUM", 2, 6, 5, 12, 14, 16, Rect2i(25, -20, 65, 60), "OVERHEAD"))
	moves.append(_create_move("JUMP_PUNCH_STRONG", 3, 9, 6, 18, 22, 20, Rect2i(30, -10, 80, 70), "OVERHEAD", true))
	
	moves.append(_create_move("JUMP_KICK_LIGHT", 1, 4, 4, 8, 9, 12, Rect2i(20, -15, 60, 60), "OVERHEAD"))
	moves.append(_create_move("JUMP_KICK_MEDIUM", 2, 7, 5, 14, 17, 18, Rect2i(25, 0, 75, 75), "OVERHEAD"))
	moves.append(_create_move("JUMP_KICK_STRONG", 3, 11, 6, 22, 26, 24, Rect2i(30, 15, 90, 90), "OVERHEAD", true))

	# Dash Moves (Dash Forward)
	moves.append(_create_move("DASHFWD_PUNCH_LIGHT", 4, 3, 3, 10, 10, 12, Rect2i(25, -70, 60, 20), "HIGH"))
	moves.append(_create_move("DASHFWD_PUNCH_MEDIUM", 4, 6, 4, 16, 18, 18, Rect2i(25, -70, 75, 25), "HIGH"))
	moves.append(_create_move("DASHFWD_PUNCH_STRONG", 4, 12, 4, 20, 25, 24, Rect2i(25, -70, 95, 35), "OVERHEAD", true))
	moves.append(_create_move("DASHFWD_KICK_LIGHT", 4, 4, 3, 14, 12, 14, Rect2i(20, -40, 70, 30), "MID"))
	moves.append(_create_move("DASHFWD_KICK_MEDIUM", 4, 8, 4, 20, 20, 20, Rect2i(20, -40, 85, 35), "MID"))
	moves.append(_create_move("DASHFWD_KICK_STRONG", 4, 14, 5, 24, 30, 26, Rect2i(20, -40, 105, 40), "OVERHEAD", true))

	# Dash Moves (Dash Back)
	moves.append(_create_move("DASHBCK_PUNCH_LIGHT", 4, 5, 2, 12, 8, 12, Rect2i(15, -75, 60, 20), "HIGH"))
	moves.append(_create_move("DASHBCK_PUNCH_MEDIUM", 4, 8, 3, 18, 15, 18, Rect2i(15, -75, 75, 25), "HIGH"))
	moves.append(_create_move("DASHBCK_PUNCH_STRONG", 4, 14, 4, 26, 25, 24, Rect2i(15, -75, 90, 30), "OVERHEAD"))
	moves.append(_create_move("DASHBCK_KICK_LIGHT", 4, 6, 2, 16, 10, 14, Rect2i(10, -35, 70, 30), "MID"))
	moves.append(_create_move("DASHBCK_KICK_MEDIUM", 4, 10, 3, 22, 18, 20, Rect2i(10, -35, 85, 35), "MID"))
	moves.append(_create_move("DASHBCK_KICK_STRONG", 4, 16, 5, 32, 28, 26, Rect2i(10, -35, 100, 40), "OVERHEAD"))
	
	# Run Moves (Running)
	moves.append(_create_move("RUN_PUNCH_LIGHT", 4, 4, 3, 10, 10, 12, Rect2i(25, -70, 60, 20), "HIGH"))
	moves.append(_create_move("RUN_PUNCH_MEDIUM", 4, 7, 4, 16, 18, 18, Rect2i(25, -70, 75, 25), "HIGH"))
	moves.append(_create_move("RUN_PUNCH_STRONG", 4, 12, 5, 22, 28, 26, Rect2i(30, -70, 100, 35), "OVERHEAD", true)) # Shoulder Tackle / Heavy lunge
	moves.append(_create_move("RUN_KICK_LIGHT", 4, 5, 3, 12, 12, 14, Rect2i(20, -20, 70, 30), "MID"))
	moves.append(_create_move("RUN_KICK_MEDIUM", 4, 9, 4, 18, 20, 20, Rect2i(20, -20, 85, 35), "MID"))
	moves.append(_create_move("RUN_KICK_STRONG", 4, 15, 6, 26, 32, 28, Rect2i(25, -20, 110, 40), "LOW", true)) # Slide / Heavy Dropkick

	# Special Moves
	var hado_l = _create_move("HADOUKEN_PUNCH_LIGHT", 5, 14, 1, 30, 60, 20, Rect2i(), "MID", false)
	hado_l.spawn_projectile = true
	hado_l.projectile_speed_x = FixedMath.to_fixed(8.0)
	hado_l.projectile_name = "HADOUKEN"
	hado_l.hitboxes.clear() # Limpa a hitbox do corpo do lutador
	moves.append(hado_l)
	
	var hado_m = _create_move("HADOUKEN_PUNCH_MEDIUM", 5, 16, 1, 32, 60, 20, Rect2i(), "MID", false)
	hado_m.spawn_projectile = true
	hado_m.projectile_speed_x = FixedMath.to_fixed(11.0)
	hado_m.projectile_name = "HADOUKEN"
	hado_m.hitboxes.clear()
	moves.append(hado_m)
	
	var hado_s = _create_move("HADOUKEN_PUNCH_STRONG", 5, 18, 1, 36, 60, 20, Rect2i(), "MID", false)
	hado_s.spawn_projectile = true
	hado_s.projectile_speed_x = FixedMath.to_fixed(14.0)
	hado_s.projectile_name = "HADOUKEN"
	hado_s.hitboxes.clear()
	moves.append(hado_s)

	# Grapples / Throws (Curto alcance, inbloqueáveis)
	var throw_m = _create_move("THROW_PUNCH_STRONG", 10, 4, 3, 22, 120, 0, Rect2i(20, -50, 45, 20), "MID", false)
	throw_m.is_throw = true
	moves.append(throw_m)
	
	var b_throw = _create_move("BACKTHROW_PUNCH_STRONG", 10, 4, 3, 22, 120, 0, Rect2i(20, -50, 45, 20), "MID", false)
	b_throw.is_throw = true
	moves.append(b_throw)

	# Wakeup / Parry (Golpes de reatividade muito rápidos e com prioridade altíssima)
	moves.append(_create_move("WAKEUP_PUNCH_MEDIUM", 5, 5, 3, 15, 15, 18, Rect2i(15, -70, 70, 30), "MID"))
	moves.append(_create_move("PARRY_PUNCH_STRONG", 5, 6, 4, 18, 30, 24, Rect2i(25, -80, 100, 40), "HIGH"))

	return moves

static func _create_move(m_name: String, priority: int, startup: int, active: int, recovery: int, damage: int, hitstun: int, hitbox: Rect2i, level: String, wall_bounce: bool = false) -> MoveDefinition:
	var m = MoveDefinition.new()
	m.name = m_name
	m.priority = priority
	m.startup = startup
	m.active = active
	m.recovery = recovery
	m.damage = damage
	m.hitstun = hitstun
	m.attack_level = level
	m.wall_bounce = wall_bounce
	
	# Lógica Automática de Target Combos Base
	if "LIGHT" in m_name:
		m.cancel_on_hit = ["LIGHT", "MEDIUM", "STRONG"]
	elif "MEDIUM" in m_name:
		m.cancel_on_hit = ["MEDIUM", "STRONG"]
	else:
		m.cancel_on_hit = []
	
	# Usamos Rect2i para otimizar geometria de inteiros:
	# Convertendo valores brutos em FixedMath internamente para aliviar o boilerplate nas linhas acima.
	m.hitboxes = [
		Rect2i(
			FixedMath.to_fixed(float(hitbox.position.x)),
			FixedMath.to_fixed(float(hitbox.position.y)),
			FixedMath.to_fixed(float(hitbox.size.x)),
			FixedMath.to_fixed(float(hitbox.size.y))
		)
	]
	
	return m
