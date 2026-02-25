class_name CommandDetector
# Detector estático de comandos.

## Detector de comandos especiais e atalhos (Dash, etc).

static func dash_forward(buffer: InputBuffer) -> bool:
	return buffer.check_sequence([Direction.Forward, Direction.Neutral, Direction.Forward], 15)

static func dash_back(buffer: InputBuffer) -> bool:
	return buffer.check_sequence([Direction.Back, Direction.Neutral, Direction.Back], 15)

static func tbag(buffer: InputBuffer) -> bool:
	# O famoso T-Bag: Baixo, Neutro, Baixo, Neutro, Baixo rápido
	return buffer.check_sequence([Direction.Down, Direction.Neutral, Direction.Down, Direction.Neutral, Direction.Down], 30)

# Stubs para comandos comuns (para evitar erros de referência no CommandResolver)
static func hadouken(buffer: InputBuffer) -> bool: 
	return buffer.check_sequence([Direction.Forward, Direction.DownForward, Direction.Down], 20) or \
		   buffer.check_sequence([Direction.Forward, Direction.Down], 15)
		   
static func tatsumaki_senpuukyaku(_buffer: InputBuffer) -> bool: return false
static func punch_combo(_buffer: InputBuffer) -> bool: return false
static func kick_combo(_buffer: InputBuffer) -> bool: return false

static func punch(buffer: InputBuffer) -> int:
	if buffer.history.size() < 2: return 0
	# Detecta soltar o botão
	if not buffer.history[0].input.punch and buffer.history[1].input.punch:
		return _count_hold(buffer, "punch")
	return 0

static func kick(buffer: InputBuffer) -> int:
	if buffer.history.size() < 2: return 0
	if not buffer.history[0].input.kick and buffer.history[1].input.kick:
		return _count_hold(buffer, "kick")
	return 0

static func throw_attempt(buffer: InputBuffer) -> int:
	if buffer.history.size() < 4: return 0
	
	# Tolerance window (e.g., 3 frames) for releasing both buttons
	var p_released_recently = false
	var k_released_recently = false
	var p_hold = 0
	var k_hold = 0
	
	for i in range(3):
		if not buffer.history[i].input.punch and buffer.history[i+1].input.punch:
			p_released_recently = true
			p_hold = _count_hold_from(buffer, "punch", i+1)
			
		if not buffer.history[i].input.kick and buffer.history[i+1].input.kick:
			k_released_recently = true
			k_hold = _count_hold_from(buffer, "kick", i+1)
			
	if p_released_recently and k_released_recently:
		# Verifica se a variação de charge entre eles é aceitável (não pode soltar um chute que segurou 2s junto com um soco q clicou agora)
		if abs(p_hold - k_hold) < 15:
			return max(p_hold, k_hold)
			
	return 0
	
static func _count_hold_from(buffer: InputBuffer, btn: String, start_idx: int) -> int:
	var frames = 0
	for i in range(start_idx, buffer.history.size()):
		var is_pressed = false
		match btn:
			"punch": is_pressed = buffer.history[i].input.punch
			"kick": is_pressed = buffer.history[i].input.kick
			"special": is_pressed = buffer.history[i].input.special
			
		if is_pressed:
			frames += 1
		else:
			break
	return frames
	
static func special(buffer: InputBuffer) -> int:
	if buffer.history.size() < 2: return 0
	if not buffer.history[0].input.special and buffer.history[1].input.special:
		return _count_hold(buffer, "special")
	return 0

static func _count_hold(buffer: InputBuffer, btn: String) -> int:
	var frames = 0
	# O frame 0 é onde soltou (false). O frame 1 é o primeiro segurado.
	for i in range(1, buffer.history.size()):
		var is_pressed = false
		match btn:
			"punch": is_pressed = buffer.history[i].input.punch
			"kick": is_pressed = buffer.history[i].input.kick
			"special": is_pressed = buffer.history[i].input.special
			
		if is_pressed:
			frames += 1
		else:
			break
	return frames
