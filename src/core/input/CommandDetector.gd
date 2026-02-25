class_name CommandDetector
# Detector estático de comandos.

## Detector de comandos especiais e atalhos (Dash, etc).

static func dash_forward(buffer: InputBuffer) -> bool:
	return buffer.check_sequence([Direction.Forward, Direction.Neutral, Direction.Forward], 15)

static func run_forward(buffer: InputBuffer) -> bool:
	return buffer.check_sequence([Direction.Forward, Direction.Neutral, Direction.Forward, Direction.Neutral, Direction.Forward], 25)

static func dash_back(buffer: InputBuffer) -> bool:
	return buffer.check_sequence([Direction.Back, Direction.Neutral, Direction.Back], 15)

# Stubs para comandos comuns (para evitar erros de referência no CommandResolver)
static func hadouken(_buffer: InputBuffer) -> bool: return false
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
