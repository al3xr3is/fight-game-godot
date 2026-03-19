extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label

var player_id: int = 0
var current_state: PlayerState
var debug_label: Label

func _ready():
	# Fixar a label de estado principal bem acima do sprite
	label.position = Vector2(-50, -250)
	
	debug_label = Label.new()
	debug_label.position = Vector2(-50, -180)
	debug_label.add_theme_font_size_override("font_size", 10)
	add_child(debug_label)

func update_from_state(state: PlayerState):
	current_state = state
	# Posicionamento (escalando de FixedMath para pixels se necessário)
	# Aqui assumimos escala 1:1 para o POC, mas poderíamos aplicar uma escala.
	position.x = FixedMath.to_float(state.x)
	position.y = FixedMath.to_float(state.y)
	
	# Direção e Escala Baseada no Hurtbox
	if sprite.texture:
		var tex_size = sprite.texture.get_size()
		var target_w = float(FixedMath.to_float(state.hurtbox.size.x))
		var target_h = float(FixedMath.to_float(state.hurtbox.size.y))
		
		sprite.scale.x = (target_w / tex_size.x) * state.facing
		sprite.scale.y = (target_h / tex_size.y)
		
		# Ajusta a posição Y do sprite para caber na raiz (chão)
		sprite.position.y = -(target_h / 2.0)
	else:
		sprite.scale.x = state.facing
	# Visual de estado (simplificado)
	match state.action_state:
		PlayerActionState.Idle: label.text = "IDLE"
		PlayerActionState.Walking: label.text = "WALK"
		PlayerActionState.Attacking: label.text = state.current_move.name if state.current_move else "ATTACK"
		PlayerActionState.Hitstun: label.text = "HIT!"
		PlayerActionState.Crouching: label.text = "CROUCH"
		PlayerActionState.Running: label.text = "RUN"
		PlayerActionState.RunStop: label.text = "STOP"
		PlayerActionState.DashingForward: label.text = "DASH FWD"
		PlayerActionState.DashingBack: label.text = "DASH BCK"
		PlayerActionState.KnockedDown: label.text = "DOWN"
		PlayerActionState.Wakeup: label.text = "WAKEUP"
		PlayerActionState.Parry: label.text = "PARRY!!"
		PlayerActionState.Blocking: label.text = "PERF BLK" if state.is_perfect_block else "BLOCK"
		PlayerActionState.Charging:
			var charge = max(state.current_punch_charge, state.current_kick_charge)
			if charge > 15: label.text = "WINDUP STRONG!"
			elif charge >= 8: label.text = "WINDUP MEDIUM"
			else: label.text = "WINDUP LIGHT"
		PlayerActionState.Dizzy: label.text = "STUNNED!"
		PlayerActionState.Taunt: label.text = "T-BAG!"
		_: label.text = str(state.action_state)

	# Cor baseada em ID ou Estado Crítico
	if state.action_state == PlayerActionState.Hitstun:
		sprite.modulate = Color(1, 0, 0, 0.9) # Vermelho puro (Levando Dano)
	elif player_id == 0:
		sprite.modulate = Color(0, 1, 1, 0.5) # Cyan semi-transparente para ver as hitboxes
	else:
		sprite.modulate = Color(1, 0.2, 0.2, 0.5)
		
	# Adiciona texto de debug detalhado
	# O HUD global vai cuidar do debug text agora
	# Apenas escondemos o debug_label local ou limpamos
	debug_label.text = ""
	
	queue_redraw()

func _draw():
	if not current_state: return
	
	var offset = Vector2(FixedMath.to_float(current_state.x), FixedMath.to_float(current_state.y))
	
	# Pushbox - Distinta por Player (P1: Cyan, P2: Magenta)
	var pb = current_state.pushbox
	var pb_rect = Rect2(FixedMath.to_float(pb.position.x) - offset.x, FixedMath.to_float(pb.position.y) - offset.y, FixedMath.to_float(pb.size.x), FixedMath.to_float(pb.size.y))
	var p_color = Color(0, 1, 1) if player_id == 0 else Color(1, 0, 1)
	draw_rect(pb_rect, Color(p_color.r, p_color.g, p_color.b, 0.15))
	draw_rect(pb_rect, Color(p_color.r, p_color.g, p_color.b, 0.8), false, 2.0)
	
	# Hurtbox (Verde) - Onde o jogador pode tomar dano
	var hb = current_state.hurtbox
	var hb_rect = Rect2(FixedMath.to_float(hb.position.x) - offset.x, FixedMath.to_float(hb.position.y) - offset.y, FixedMath.to_float(hb.size.x), FixedMath.to_float(hb.size.y))
	draw_rect(hb_rect, Color(0, 1, 0, 0.2))
	draw_rect(hb_rect, Color(0, 1, 0, 0.8), false, 2.0)
	
	# Hitboxes (Vermelho) - Com 'X' central para precisão visual
	for hitb in current_state.active_hitboxes:
		var hit_rect = Rect2(FixedMath.to_float(hitb.position.x) - offset.x, FixedMath.to_float(hitb.position.y) - offset.y, FixedMath.to_float(hitb.size.x), FixedMath.to_float(hitb.size.y))
		draw_rect(hit_rect, Color(1, 0, 0, 0.4))
		draw_rect(hit_rect, Color(1, 0, 0, 0.9), false, 2.0)
		var cx = hit_rect.position.x + hit_rect.size.x / 2.0
		var cy = hit_rect.position.y + hit_rect.size.y / 2.0
		draw_line(Vector2(cx-5, cy-5), Vector2(cx+5, cy+5), Color(1,0,0,0.8), 2.0)
		draw_line(Vector2(cx-5, cy+5), Vector2(cx+5, cy-5), Color(1,0,0,0.8), 2.0)

	# --- FACING INDICATOR (Seta Visual) ---
	var center_x = FixedMath.to_float(pb.position.x) - offset.x + FixedMath.to_float(pb.size.x) / 2.0
	var head_y = FixedMath.to_float(hb.position.y) - offset.y - 20.0
	var arrow_len = 60.0
	var tip_x = center_x + (current_state.facing * arrow_len)
	
	var arrow_color = Color(1, 1, 0, 0.9) # Amarelo por padrão
	if current_state.action_state in [PlayerActionState.DashingForward, PlayerActionState.Running]:
		arrow_color = Color(1, 0.4, 0, 1.0) # Laranja quando avançando rápido
	elif current_state.action_state == PlayerActionState.DashingBack:
		arrow_color = Color(0.4, 0.4, 1.0, 1.0) # Azulado quando recuando
		
	draw_line(Vector2(center_x, head_y), Vector2(tip_x, head_y), arrow_color, 4.0)
	draw_line(Vector2(tip_x, head_y), Vector2(tip_x - current_state.facing * 12, head_y - 10), arrow_color, 4.0)
	draw_line(Vector2(tip_x, head_y), Vector2(tip_x - current_state.facing * 12, head_y + 10), arrow_color, 4.0)

	_draw_charge_bar()
	_draw_frame_bar()

func _draw_charge_bar() -> void:
	if not current_state: return
	
	# Usar o maior carregamento atual
	var charge = max(current_state.current_punch_charge, current_state.current_kick_charge)
	if charge == 0: return
	
	var bar_width = 80.0
	var bar_height = 8.0
	
	# Posição local bem acima da cabeça (y negativo porque a raiz do node é no chão)
	var head_y = -210.0
	var bar_rect = Rect2(-bar_width / 2.0, head_y, bar_width, bar_height)
	
	# Fundo da barra
	draw_rect(bar_rect, Color(0, 0, 0, 0.6))
	
	# Preenchimento (até 30 frames para capar a barra graficamente)
	var fill_ratio = clamp(float(charge) / 30.0, 0.0, 1.0)
	var fill_w = bar_width * fill_ratio
	
	var charge_color = Color(0, 0.8, 1) # Azul (Light)
	if charge >= 15: charge_color = Color(1, 0.2, 0.2) # Vermelho (Strong)
	elif charge >= 8: charge_color = Color(1, 0.8, 0) # Amarelo (Medium)
	
	draw_rect(Rect2(bar_rect.position.x, bar_rect.position.y, fill_w, bar_height), charge_color)
	draw_rect(bar_rect, Color(1, 1, 1, 0.8), false, 1.0)

func _draw_frame_bar() -> void:
	if not current_state or not current_state.current_move: return
	if current_state.action_state != PlayerActionState.Attacking: return
	
	var move = current_state.current_move
	var total_frames = move.startup + move.active + move.recovery
	if total_frames <= 0: return
	
	var bar_width = 100.0
	var bar_height = 10.0
	# Fixa a barra logo abaixo da barra de charge
	var start_x = -50.0
	var start_y = -195.0
	
	var startup_w = bar_width * (float(move.startup) / total_frames)
	var active_w = bar_width * (float(move.active) / total_frames)
	var recovery_w = bar_width * (float(move.recovery) / total_frames)
	
	# Fundo dividido
	draw_rect(Rect2(start_x, start_y, startup_w, bar_height), Color(0.8, 0.8, 0.8, 0.6)) # Cinza (Startup)
	draw_rect(Rect2(start_x + startup_w, start_y, active_w, bar_height), Color(1, 0, 0, 0.8)) # Vermelho (Active)
	draw_rect(Rect2(start_x + startup_w + active_w, start_y, recovery_w, bar_height), Color(0.2, 0.2, 0.8, 0.6)) # Azul (Recovery)
	
	# Progresso atual (Uma linha amarela/branca deslizando sob o background ou preenchendo)
	var current_frame = clamp(current_state.frame_in_state, 0, total_frames)
	var progress_x = start_x + bar_width * (float(current_frame) / total_frames)
	
	# Desenha uma marcação no frame atual
	draw_line(Vector2(progress_x, start_y - 2), Vector2(progress_x, start_y + bar_height + 2), Color(1, 1, 0, 1), 2.0)
	
	# Borda geral
	draw_rect(Rect2(start_x, start_y, bar_width, bar_height), Color(1, 1, 1, 0.5), false, 1.0)

func _dir_to_string(dir: int) -> String:
	match dir:
		Direction.Up: return "U"
		Direction.Down: return "D"
		Direction.Forward: return "Fwd"
		Direction.Back: return "Bck"
		Direction.UpForward: return "UFwd"
		Direction.UpBack: return "UBck"
		Direction.DownForward: return "DFwd"
		Direction.DownBack: return "DBck"
		_: return "N"
