class_name InputBuffer
extends Resource

## Armazena o histórico recente de inputs para detecção de comandos.

const MAX_SIZE = 60 # 1 segundo a 60fps

var history = [] # Array de dicionários {input: PlayerInput, relative_dir: int}

func push(input: PlayerInput, facing: int) -> void:
	var relative_dir = input.direction
	history.push_front({"input": input, "relative_dir": relative_dir})
	if history.size() > MAX_SIZE:
		history.pop_back()

func get_latest_direction() -> int:
	if history.size() == 0: return Direction.Neutral
	return history[0].relative_dir

func check_sequence(sequence: Array, max_window: int) -> bool:
	if history.size() < sequence.size(): return false
	
	var current_idx = 0
	var history_idx = 0
	var last_seen_dir = -1
	
	while history_idx < history.size() and history_idx < max_window:
		var dir = history[history_idx].relative_dir
		
		# Ignora frames seguidos com a mesma direção exata (Holding)
		if dir == last_seen_dir:
			history_idx += 1
			continue
			
		last_seen_dir = dir
		
		if dir == sequence[current_idx]:
			current_idx += 1
			if current_idx == sequence.size(): return true
			
		history_idx += 1
		
	return false

func check_just_pressed(dirs: Array, window: int) -> bool:
	if history.size() < 2: return false
	
	var max_idx = min(history.size() - 1, window)
	for i in range(max_idx):
		if history[i].relative_dir in dirs:
			# Checa se no frame anterior (i+1 na história) a direção NÃO era uma das escolhidas
			# Isso indica que acabou de ser pressionado nesta janela
			if i + 1 < history.size() and not (history[i+1].relative_dir in dirs):
				return true
	return false

func to_dict() -> Dictionary:
	var h = []
	for item in history:
		h.append({"i": item.input.to_dict(), "r": item.relative_dir})
	return {"h": h}

func from_dict(d: Dictionary) -> void:
	history.clear()
	for item in d["h"]:
		var pi = PlayerInput.new()
		pi.from_dict(item["i"])
		history.append({"input": pi, "relative_dir": item["r"]})
