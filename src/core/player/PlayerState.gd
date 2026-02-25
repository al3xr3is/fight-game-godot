class_name PlayerState
extends Resource

## Classe que contém todo o estado mutável de um jogador.
## Utiliza matemática de ponto fixo para garantir determinismo.

@export var x: int = 0
@export var y: int = 0
@export var velocity_x: int = 0
@export var velocity_y: int = 0
@export var is_on_ground: bool = true
@export var facing: int = 1 # 1: Direita, -1: Esquerda
@export var health: int = 1000

# Ref: InputBuffer será implementado separadamente
var input_buffer = null 

@export var action_state: int = PlayerActionState.Idle
@export var frame_in_state: int = 0
@export var jump_hold_frames: int = 0
@export var jump_velocity_x: int = 0
@export var charge_frames: int = 0
@export var charging_button: String = "" # "punch", "kick", "special"
@export var current_punch_charge: int = 0
@export var current_kick_charge: int = 0
@export var spawn_projectile_request: Resource = null

var current_move = null 
var previous_input = null 
var last_input = null 

@export var last_attack_hit: bool = false
@export var last_attack_blocked: bool = false
@export var hitstun_frames: int = 0
@export var guardstun_frames: int = 0
@export var is_blocking_high: bool = false
@export var is_blocking_low: bool = false
@export var is_perfect_block: bool = false
@export var is_attack_active: bool = false
@export var combo_count: int = 0
@export var is_wall_bouncing: bool = false
@export var chain_combos: int = 0
@export var current_attack_strength: String = ""
@export var current_attack_quality: String = "NORMAL" # NORMAL, PERFECT, GLANCING
@export var frame_advantage: int = 0

@export var stamina_movement: int = 1000
@export var stamina_attack: int = 1000
@export var stamina_defense: int = 1000
@export var exhaust_movement_frames: int = 0
@export var exhaust_attack_frames: int = 0
@export var exhaust_defense_frames: int = 0
@export var guard_broken_modifier: bool = false

@export var stun_meter: int = 0
@export var stun_decay_timer: int = 0
@export var wakeup_into_dizzy: bool = false

# Caixas de colisão simplificadas para o POC
# Usando Rect2i para melhor performance e tipagem em lógica de inteiros
@export var hurtbox: Rect2i = Rect2i()
@export var pushbox: Rect2i = Rect2i()

@export_group("Movement Stats")
@export var run_accel: int = 600 # FixedMath.to_fixed(0.6)
@export var run_max_speed: int = 5500 # FixedMath.to_fixed(5.5)
@export var run_stop_frames: int = 15
@export var backdash_speed: int = 7000 # FixedMath.to_fixed(7.0)
@export var backdash_frames: int = 8
@export var backdash_recovery_frames: int = 10

@export_group("Knockdown Stats")
@export var knockdown_frames: int = 0
@export var wakeup_frames: int = 0
@export var quick_stand: bool = false

@export var active_hitboxes: Array[Rect2i] = []
