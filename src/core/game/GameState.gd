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
