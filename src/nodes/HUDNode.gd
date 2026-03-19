extends Control
class_name HUDNode

var game_state: GameState

func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)

func _process(_delta):
	# Redesenha o HUD a cada frame da engine para manter sincronizado com a view
	queue_redraw()

func _draw():
	if not game_state: return
	
	_draw_health_bars()
	_draw_stun_bars()
	_draw_stamina_bars()
	_draw_combo_counters()
	_draw_debug_stats()

func _draw_combo_counters():
	var screen_w = get_viewport().get_visible_rect().size.x
	var margin_top = 180.0 # Abaixo das barras de vida
	var margin_side = 400.0
	var font = ThemeDB.fallback_font
	
	var p1 = game_state.players[0]
	var p2 = game_state.players[1]
	
	# Se P2 está apanhando -> P1 (Esquerda) está combando
	if p2.combo_count >= 2:
		var num_str = str(p2.combo_count)
		var text_str = "HITS"
		var pos = Vector2(margin_side, margin_top)
		
		# Número Gigante
		draw_string_outline(font, pos, num_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 72, 6, Color.BLACK)
		draw_string(font, pos, num_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 72, Color(1.0, 0.4, 0.0))
		
		# Texto "HITS" Menor ao lado
		var num_size = font.get_string_size(num_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 72)
		var text_pos = pos + Vector2(num_size.x + 8, 0)
		draw_string_outline(font, text_pos, text_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 4, Color.BLACK)
		draw_string(font, text_pos, text_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(1.0, 0.8, 0.2))
		
	# Se P1 está apanhando -> P2 (Direita) está combando
	if p1.combo_count >= 2:
		var num_str = str(p1.combo_count)
		var text_str = "HITS"
		
		# Medir para alinhar pela direita
		var num_size = font.get_string_size(num_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 72)
		var text_size = font.get_string_size(text_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 36)
		
		var total_w = num_size.x + 8 + text_size.x
		var start_x = screen_w - margin_side - total_w
		
		var pos = Vector2(start_x, margin_top)
		draw_string_outline(font, pos, num_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 72, 6, Color.BLACK)
		draw_string(font, pos, num_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 72, Color(1.0, 0.4, 0.0))
		
		var text_pos = pos + Vector2(num_size.x + 8, 0)
		draw_string_outline(font, text_pos, text_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 4, Color.BLACK)
		draw_string(font, text_pos, text_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(1.0, 0.8, 0.2))

func _draw_stun_bars():
	var screen_w = get_viewport().get_visible_rect().size.x
	var margin_top = 85.0 # Entre vida e staminas
	var margin_side = 50.0
	var bar_w = 450.0
	var bar_h = 5.0
	
	for i in [0, 1]:
		var p = game_state.players[i]
		var ratio = float(p.stun_meter) / 1000.0
		
		# Se estiver em Dizzy, a barra fica vermelha e drena com base no timer
		var is_dizzy = p.action_state == PlayerActionState.Dizzy
		if is_dizzy:
			ratio = 1.0 - (float(p.frame_in_state) / max(float(max(p.stun_decay_timer, 1)), 1.0))
			
		var start_x = margin_side if i == 0 else screen_w - margin_side - bar_w
		
		# Fundo
		draw_rect(Rect2(start_x, margin_top, bar_w, bar_h), Color(0.2, 0.2, 0.2, 0.8))
		
		var fill_color = Color(1.0, 1.0, 0.4) if not is_dizzy else Color(1.0, 0.0, 0.0)
		var fill_w = bar_w * ratio
		
		if i == 0:
			draw_rect(Rect2(start_x + bar_w - fill_w, margin_top, fill_w, bar_h), fill_color)
		else:
			draw_rect(Rect2(start_x, margin_top, fill_w, bar_h), fill_color)

func _draw_stamina_bars():
	var screen_w = get_viewport().get_visible_rect().size.x
	var margin_top = 95.0 # Abaixo das barras de stun
	var margin_side = 50.0
	var bar_w = 140.0
	var bar_h = 10.0
	var spacing = 15.0
	
	for i in [0, 1]:
		var p = game_state.players[i]
		
		# Azul: Movimento, Vermelho: Ataque, Verde: Defesa
		var staminas = [
			{"val": p.stamina_movement, "exhaust": p.exhaust_movement_frames, "color": Color(0.2, 0.6, 1.0)},
			{"val": p.stamina_attack, "exhaust": p.exhaust_attack_frames, "color": Color(1.0, 0.3, 0.3)},
			{"val": p.stamina_defense, "exhaust": p.exhaust_defense_frames, "color": Color(0.3, 0.9, 0.3)}
		]
		
		var start_x = margin_side if i == 0 else screen_w - margin_side - (bar_w * 3 + spacing * 2)
		
		for j in range(3):
			var s = staminas[j]
			var x = start_x + j * (bar_w + spacing)
			var ratio = float(s.val) / 1000.0
			
			var fill_color = s.color
			var bg_color = Color(0.1, 0.1, 0.1, 0.8)
			var border_color = Color.WHITE
			
			if s.exhaust > 0:
				fill_color = Color(0.4, 0.4, 0.4) # Cinza se esgotado
				if (s.exhaust / 10) % 2 == 0:
					border_color = Color(1.0, 0.2, 0.2) # Pisca vermelho na borda
			
			# Background
			draw_rect(Rect2(x, margin_top, bar_w, bar_h), bg_color)
			# Fill
			var fill_w = bar_w * ratio
			if i == 0:
				draw_rect(Rect2(x + bar_w - fill_w, margin_top, fill_w, bar_h), fill_color)
			else:
				draw_rect(Rect2(x, margin_top, fill_w, bar_h), fill_color)
				
			# Borda
			draw_rect(Rect2(x, margin_top, bar_w, bar_h), border_color, false, 2.0)

func _draw_health_bars():
	var screen_w = get_viewport().get_visible_rect().size.x
	var margin_top = 40.0
	var margin_side = 50.0
	var bar_w = 450.0
	var bar_h = 40.0
	
	var p1 = game_state.players[0]
	var p2 = game_state.players[1]
	
	var p1_hp_ratio = float(p1.health) / 1000.0
	var p2_hp_ratio = float(p2.health) / 1000.0
	
	# P1 Background (Vermelho escuro)
	draw_rect(Rect2(margin_side, margin_top, bar_w, bar_h), Color(0.3, 0.0, 0.0, 0.8))
	# P1 Fill (Amarelo sf6 vibrante)
	var p1_fill_w = bar_w * p1_hp_ratio
	# A barra do P1 enche da direita para a esquerda (encosta no centro da tela)
	draw_rect(Rect2(margin_side + bar_w - p1_fill_w, margin_top, p1_fill_w, bar_h), Color(1.0, 0.8, 0.1, 1.0))
	draw_rect(Rect2(margin_side, margin_top, bar_w, bar_h), Color(1.0, 1.0, 1.0, 1.0), false, 3.0)
	
	# P2 Background
	var p2_start_x = screen_w - margin_side - bar_w
	draw_rect(Rect2(p2_start_x, margin_top, bar_w, bar_h), Color(0.3, 0.0, 0.0, 0.8))
	# P2 Fill
	var p2_fill_w = bar_w * p2_hp_ratio
	# A barra do P2 enche da esquerda para a direita (encosta no centro da tela)
	draw_rect(Rect2(p2_start_x, margin_top, p2_fill_w, bar_h), Color(1.0, 0.8, 0.1, 1.0))
	draw_rect(Rect2(p2_start_x, margin_top, bar_w, bar_h), Color(1.0, 1.0, 1.0, 1.0), false, 3.0)
	
	# Nomes
	var font = ThemeDB.fallback_font
	draw_string(font, Vector2(margin_side + 10, margin_top + 28), "PLAYER 1", HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_string(font, Vector2(p2_start_x + bar_w - 110, margin_top + 28), "PLAYER 2", HorizontalAlignment.HORIZONTAL_ALIGNMENT_RIGHT, -1, 24, Color.WHITE)

func _draw_debug_stats():
	var screen_w = size.x
	var box_y = 140.0
	var box_w = 280.0
	var box_h = 190.0
	var margin_side = 50.0
	
	var font = ThemeDB.fallback_font
	
	for i in [0, 1]:
		var p = game_state.players[i]
		var box_x = margin_side if i == 0 else screen_w - margin_side - box_w
		
		# Fundo preto translúcido
		draw_rect(Rect2(box_x, box_y, box_w, box_h), Color(0.0, 0.0, 0.0, 0.7))
		draw_rect(Rect2(box_x, box_y, box_w, box_h), Color(0.5, 0.5, 0.5, 0.5), false, 1.0)
		
		# Montando string
		var dir_str = _dir_to_string(p.last_input.direction) if p.last_input else "N"
		var btn_str = ""
		if p.last_input:
			if p.last_input.punch: btn_str += "[P] "
			if p.last_input.kick: btn_str += "[K] "
			if p.last_input.special: btn_str += "[S] "
			
		var move_str = p.current_move.name if p.current_move else "None"
		if p.current_move and p.current_attack_quality == "PERFECT":
			move_str += " [PERFECT!]"
		elif p.current_move and p.current_attack_quality == "GLANCING":
			move_str += " [GLANCING]"
		
		var lines = [
			"STATE: %s" % _state_to_string(p.action_state),
			"FRAME: %d" % p.frame_in_state,
			"VEL: (%.1f, %.1f)" % [FixedMath.to_float(p.velocity_x), FixedMath.to_float(p.velocity_y)],
			"INPUT DIR: %s" % dir_str,
			"BUTTONS: %s" % (btn_str if btn_str != "" else "None"),
			"MOVE: %s" % move_str,
			"HITS: %d" % p.combo_count,
			"HITSTUN: %d" % p.hitstun_frames
		]
		
		var text_y = box_y + 20
		for line in lines:
			draw_string(font, Vector2(box_x + 10, text_y), line, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
			text_y += 20
			
		# Renderiza Frame Advantage colorido ao final
		var adv_str = "ADV: 0"
		var adv_color = Color.WHITE
		if p.frame_advantage > 0:
			adv_str = "ADV: +%d" % p.frame_advantage
			adv_color = Color(0.2, 0.8, 1.0) # Azul
		elif p.frame_advantage < 0:
			adv_str = "PUNISH: %d" % p.frame_advantage
			adv_color = Color(1.0, 0.2, 0.2) # Vermelho
			
		draw_string(font, Vector2(box_x + 10, text_y), adv_str, HorizontalAlignment.HORIZONTAL_ALIGNMENT_LEFT, -1, 14, adv_color)

func _dir_to_string(dir: int) -> String:
	match dir:
		Direction.Up: return "Up"
		Direction.Down: return "Down"
		Direction.Forward: return "Fwd"
		Direction.Back: return "Back"
		Direction.UpForward: return "Up-Fwd"
		Direction.UpBack: return "Up-Back"
		Direction.DownForward: return "Down-Fwd"
		Direction.DownBack: return "Down-Back"
		_: return "Neutral"

func _state_to_string(st: int) -> String:
	match st:
		PlayerActionState.Idle: return "Idle"
		PlayerActionState.Walking: return "Walking"
		PlayerActionState.Attacking: return "Attacking"
		PlayerActionState.Hitstun: return "Hitstun"
		PlayerActionState.Crouching: return "Crouching"
		PlayerActionState.Running: return "Running"
		PlayerActionState.RunStop: return "RunStop"
		PlayerActionState.DashingForward: return "Dash Fwd"
		PlayerActionState.DashingBack: return "Dash Bck"
		PlayerActionState.KnockedDown: return "KnockedDown"
		PlayerActionState.Wakeup: return "Wakeup"
		PlayerActionState.Blocking: return "Blocking"
		PlayerActionState.Parry: return "Parry"
		_: return "Unknown"
