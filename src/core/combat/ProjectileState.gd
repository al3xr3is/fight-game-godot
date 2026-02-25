class_name ProjectileState
extends Resource

## Armazena o estado volátil de um projétil ativo no jogo.

@export var id: int = 0
@export var owner_id: int = 0 # 0 para P1, 1 para P2
@export var active: bool = false
@export var x: int = 0
@export var y: int = 0
@export var velocity_x: int = 0
@export var velocity_y: int = 0
@export var facing: int = 1

# Física e ataque
@export var active_hitbox: Rect2i = Rect2i()
@export var damage: int = 100
@export var push_force: int = 30000 
@export var hitstun: int = 25
@export var blockstun: int = 15
@export var stun_damage: int = 250
@export var hitstop: int = 12

# Estado visual
@export var total_frames: int = 0
@export var name: String = "HADOUKEN"
