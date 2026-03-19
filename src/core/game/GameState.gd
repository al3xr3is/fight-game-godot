class_name GameState
extends Resource

## Armazena o estado completo do jogo em um determinado frame.

enum RoundResult {
	Ongoing,
	Player1Wins,
	Player2Wins,
	Draw
}

@export var frame: int = 0
@export var players: Array[PlayerState] = []
@export var projectiles: Array[ProjectileState] = []
@export var hitstop_frames: int = 0
@export var round_result: int = RoundResult.Ongoing

func _init():
	players = [PlayerState.new(), PlayerState.new()]
	for p in players:
		p.input_buffer = InputBuffer.new()

func to_dict() -> Dictionary:
	var p_dicts = []
	for p in players: p_dicts.append(p.to_dict())
	var proj_dicts = []
	for proj in projectiles: proj_dicts.append(proj.to_dict())
	return {
		"frame": frame,
		"players": p_dicts,
		"projectiles": proj_dicts,
		"hitstop_frames": hitstop_frames,
		"round_result": round_result
	}

func from_dict(d: Dictionary) -> void:
	frame = d["frame"]
	hitstop_frames = d["hitstop_frames"]
	round_result = d["round_result"]
	
	# Restaurar jogadores
	for i in range(2):
		players[i].from_dict(d["players"][i])
		
	# Restaurar projéteis
	var p_arr = d["projectiles"]
	if projectiles.size() != p_arr.size():
		projectiles.resize(p_arr.size())
		for i in range(p_arr.size()):
			if not projectiles[i]: projectiles[i] = ProjectileState.new()
			
	for i in range(p_arr.size()):
		projectiles[i].from_dict(p_arr[i])
