class_name MovementSystem
# Atuadores estáticos de movimento.

## Sistema responsável por lidar com a locomoção horizontal, pulos e gravidade em GDScript.

static func GROUND_ACCEL() -> int: return FixedMath.to_fixed(0.5)
static func GROUND_FRICTION() -> int: return FixedMath.to_fixed(0.8)
static func MAX_WALK_SPEED() -> int: return FixedMath.to_fixed(3.5)
static func JUMP_FORCE() -> int: return FixedMath.to_fixed(-15.0) # Força para o pulo ALTO
static func HOP_FORCE() -> int: return FixedMath.to_fixed(-10.0)  # Força para o pulo BAIXO
static func JUMP_SUSTAIN_FORCE() -> int: return FixedMath.to_fixed(-1.2)
static func MAX_JUMP_SUSTAIN_FRAMES() -> int: return 6
static func GRAVITY() -> int: return FixedMath.to_fixed(0.9)
static func MAX_FALL_SPEED() -> int: return FixedMath.to_fixed(20.0)

static func update(player: PlayerState, input: PlayerInput) -> void:
	apply_gravity(player)
	apply_horizontal(player, input)

static func apply_horizontal(player: PlayerState, input: PlayerInput) -> void:
	if player.action_state == PlayerActionState.DashingForward:
		# Fase ativa do dash forward (vamos assumir 12 frames ativos e 6 de rec)
		if player.frame_in_state < 12:
			var speed = FixedMath.to_fixed(5.5)
			player.velocity_x = speed if player.facing == 1 else -speed
		else:
			if player.velocity_x > 0:
				player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x < 0: player.velocity_x = 0
			elif player.velocity_x < 0:
				player.velocity_x = FixedMath.add(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x > 0: player.velocity_x = 0
		# A posição x será atualizada localmente antes do early return
		_apply_velocity_and_clamp(player)
		return

	if player.action_state == PlayerActionState.DashingBack:
		# Fase ativa do dash
		if player.frame_in_state < player.backdash_frames:
			player.velocity_x = -player.backdash_speed if player.facing == 1 else player.backdash_speed
		else:
			# Fase de recuperação (atrito)
			if player.velocity_x > 0:
				player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x < 0: player.velocity_x = 0
			elif player.velocity_x < 0:
				player.velocity_x = FixedMath.add(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x > 0: player.velocity_x = 0
				
				
		# A posição x será atualizada localmente antes do early return
		_apply_velocity_and_clamp(player)
		return

	if player.action_state == PlayerActionState.Running:
		# Aceleração até a velocidade máxima da corrida
		var run_accel = FixedMath.to_fixed(0.8)
		var run_max = FixedMath.to_fixed(9.0)
		var target_speed = run_max if player.facing == 1 else -run_max
		
		if target_speed > 0:
			player.velocity_x = FixedMath.add(player.velocity_x, run_accel)
			if player.velocity_x > target_speed: player.velocity_x = target_speed
		else:
			player.velocity_x = FixedMath.sub(player.velocity_x, run_accel)
			if player.velocity_x < target_speed: player.velocity_x = target_speed
			
		_apply_velocity_and_clamp(player)
		return
		
	if player.action_state == PlayerActionState.RunStop:
		# Freando a corrida
		if player.velocity_x > 0:
			player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_FRICTION())
			if player.velocity_x < 0: player.velocity_x = 0
		elif player.velocity_x < 0:
			player.velocity_x = FixedMath.add(player.velocity_x, GROUND_FRICTION())
			if player.velocity_x > 0: player.velocity_x = 0
			
		_apply_velocity_and_clamp(player)
		return

	if player.action_state == PlayerActionState.KnockedDown:
		# Se já está no chão, aplica atrito para deslizar e não acelera
		if player.is_on_ground:
			if player.velocity_x > 0:
				player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x < 0: player.velocity_x = 0
			elif player.velocity_x < 0:
				player.velocity_x = FixedMath.add(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x > 0: player.velocity_x = 0
		_apply_velocity_and_clamp(player)
		return
		
	if player.action_state == PlayerActionState.Wakeup:
		# O jogador não se move no Wakeup
		player.velocity_x = 0
		return

	var can_move = player.action_state != PlayerActionState.Hitstun and \
				   player.action_state != PlayerActionState.Attacking and \
				   player.action_state != PlayerActionState.Charging and \
				   player.action_state != PlayerActionState.Crouching and \
				   player.action_state != PlayerActionState.ThrowTech and \
				   player.action_state != PlayerActionState.Dizzy and \
				   player.action_state != PlayerActionState.Taunt and \
				   player.guardstun_frames <= 0

	var target_velocity = 0

	if can_move and player.is_on_ground:
		var walk_speed = MAX_WALK_SPEED()
		var back_speed = FixedMath.to_fixed(2.56)

		match input.direction:
			Direction.Forward, Direction.DownForward, Direction.UpForward:
				target_velocity = walk_speed if player.facing == 1 else -walk_speed
			Direction.Back, Direction.DownBack, Direction.UpBack:
				target_velocity = -back_speed if player.facing == 1 else back_speed
			_:
				target_velocity = 0

		if target_velocity > 0:
			player.velocity_x = FixedMath.add(player.velocity_x, GROUND_ACCEL())
			if player.velocity_x > target_velocity: player.velocity_x = target_velocity
		elif target_velocity < 0:
			player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_ACCEL())
			if player.velocity_x < target_velocity: player.velocity_x = target_velocity
		else:
			if player.velocity_x > 0:
				player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x < 0: player.velocity_x = 0
			elif player.velocity_x < 0:
				player.velocity_x = FixedMath.add(player.velocity_x, GROUND_FRICTION())
				if player.velocity_x > 0: player.velocity_x = 0
				
	elif not can_move and player.is_on_ground:
		if player.velocity_x > 0:
			player.velocity_x = FixedMath.sub(player.velocity_x, GROUND_FRICTION())
			if player.velocity_x < 0: player.velocity_x = 0
		elif player.velocity_x < 0:
			player.velocity_x = FixedMath.add(player.velocity_x, GROUND_FRICTION())
			if player.velocity_x > 0: player.velocity_x = 0
	elif not player.is_on_ground:
		# No ar, a velocidade horizontal é constante baseada no momento do pulo
		player.velocity_x = player.jump_velocity_x

	_apply_velocity_and_clamp(player)

static func _apply_velocity_and_clamp(player: PlayerState) -> void:
	player.x = FixedMath.add(player.x, player.velocity_x)
	
	# Clamp Stage Boundaries (Paredes Lógicas: 60px à esquerda, 1220px à direita)
	var left_wall = FixedMath.to_fixed(60.0)
	var right_wall = FixedMath.to_fixed(1220.0)
	
	if player.x < left_wall:
		player.x = left_wall
		if player.is_wall_bouncing:
			_trigger_wall_bounce(player, 1) # Wall bounce para a direita
		else:
			player.velocity_x = 0
	elif player.x > right_wall:
		player.x = right_wall
		if player.is_wall_bouncing:
			_trigger_wall_bounce(player, -1) # Wall bounce para a esquerda
		else:
			player.velocity_x = 0

static func _trigger_wall_bounce(player: PlayerState, direction: int) -> void:
	player.is_wall_bouncing = false
	
	# Retém a força do knockback (aprox 70%) e inverte a direção
	var bounce_speed = FixedMath.to_fixed(10.0) # hardcode bounce velocity for visibility
	player.velocity_x = bounce_speed if direction == 1 else -bounce_speed
	
	# Joga o personagem pra cima
	player.velocity_y = FixedMath.to_fixed(-10.0)
	player.is_on_ground = false
	
	# Aumenta consideravelmente o tempo de atordoamento para permitir combos de rebote
	player.hitstun_frames += 40
	player.combo_count += 1 # Conta extra pro visual do combo
	
	# Define a velocidade de pulo para a inércia aérea
	player.jump_velocity_x = player.velocity_x

static func apply_gravity(player: PlayerState) -> void:
	if player.is_on_ground: return

	player.velocity_y = FixedMath.add(player.velocity_y, GRAVITY())
	if player.velocity_y > MAX_FALL_SPEED():
		player.velocity_y = MAX_FALL_SPEED()

	player.y = FixedMath.add(player.y, player.velocity_y)

	# Chão está em 600.0 (definido no MainGame.gd)
	var ground_y = FixedMath.to_fixed(600.0)
	if player.y >= ground_y:
		player.y = ground_y
		player.velocity_y = 0
		if player.action_state != PlayerActionState.KnockedDown:
			player.velocity_x = 0
		player.is_on_ground = true

static func apply_jump(player: PlayerState, input: PlayerInput, is_high: bool = true) -> void:
	if not player.is_on_ground: return
	player.velocity_y = JUMP_FORCE() if is_high else HOP_FORCE()
	player.y = player.y - FixedMath.to_fixed(1.0)
	player.is_on_ground = false
	player.jump_hold_frames = 0
	
	# Calcula o momentum horizontal do pulo
	var dir = input.direction
	var is_forward = dir in [Direction.UpForward]
	var is_back = dir in [Direction.UpBack]
	
	# Pulo neutro
	player.jump_velocity_x = 0
	
	# Se pulou pra frente
	if is_forward:
		var base_jump_speed = FixedMath.to_fixed(4.5)
		# Se já estava com velocidade alta (run/dash), herda. Senão, usa velocidade padrão de pulo
		var current_speed = abs(player.velocity_x)
		var jump_speed = current_speed if current_speed > base_jump_speed else base_jump_speed
		player.jump_velocity_x = jump_speed if player.facing == 1 else -jump_speed
		
	# Se pulou pra trás
	elif is_back:
		var base_jump_speed = FixedMath.to_fixed(3.5)
		var current_speed = abs(player.velocity_x)
		var jump_speed = current_speed if current_speed > base_jump_speed else base_jump_speed
		player.jump_velocity_x = -jump_speed if player.facing == 1 else jump_speed

static func apply_jump_sustain(player: PlayerState) -> void:
	if player.is_on_ground or player.jump_hold_frames >= MAX_JUMP_SUSTAIN_FRAMES(): return
	player.velocity_y = FixedMath.add(player.velocity_y, JUMP_SUSTAIN_FORCE())
	player.jump_hold_frames += 1

static func update_facing(p1: PlayerState, p2: PlayerState) -> void:
	_update_single_facing(p1, p2)
	_update_single_facing(p2, p1)

static func _update_single_facing(player: PlayerState, opponent: PlayerState) -> void:
	# Só vira se estiver no chão e em estados que permitem rotacionar
	if not player.is_on_ground: return
	
	if player.action_state in [
		PlayerActionState.Attacking, 
		PlayerActionState.Hitstun, 
		PlayerActionState.Blocking, 
		PlayerActionState.KnockedDown,
		PlayerActionState.Wakeup,
		PlayerActionState.DashingBack,
		PlayerActionState.DashingForward,
		PlayerActionState.Dizzy,
		PlayerActionState.RunStop,
		PlayerActionState.Running,
		PlayerActionState.ThrowTech
	]: return
	
	if player.guardstun_frames > 0: return
	
	if player.x < opponent.x:
		player.facing = 1
	elif player.x > opponent.x:
		player.facing = -1
