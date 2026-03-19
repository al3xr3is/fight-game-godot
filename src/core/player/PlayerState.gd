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

func to_dict() -> Dictionary:
	var d = {
		"x": x, "y": y, "vx": velocity_x, "vy": velocity_y,
		"g": is_on_ground, "f": facing, "hp": health,
		"ib": input_buffer.to_dict() if input_buffer else {},
		"as": action_state, "fis": frame_in_state, "jhf": jump_hold_frames,
		"jvx": jump_velocity_x, "cf": charge_frames, "cb": charging_button,
		"cpc": current_punch_charge, "ckc": current_kick_charge,
		"lah": last_attack_hit, "lab": last_attack_blocked,
		"hf": hitstun_frames, "gf": guardstun_frames, "cm": current_move.name if current_move else "",
		"mbh": is_blocking_high, "mbl": is_blocking_low, "ipb": is_perfect_block,
		"iaa": is_attack_active, "cc": combo_count, "iwb": is_wall_bouncing,
		"chc": chain_combos, "cas": current_attack_strength, "caq": current_attack_quality,
		"fa": frame_advantage,
		"sm": stamina_movement, "sa": stamina_attack, "sd": stamina_defense,
		"emf": exhaust_movement_frames, "eaf": exhaust_attack_frames, "edf": exhaust_defense_frames,
		"gbm": guard_broken_modifier,
		"stm": stun_meter, "sdt": stun_decay_timer, "wid": wakeup_into_dizzy,
		"hb": [hurtbox.position.x, hurtbox.position.y, hurtbox.size.x, hurtbox.size.y],
		"pb": [pushbox.position.x, pushbox.position.y, pushbox.size.x, pushbox.size.y]
	}
	
	var ahb = []
	for rect in active_hitboxes:
		ahb.append([rect.position.x, rect.position.y, rect.size.x, rect.size.y])
	d["ahb"] = ahb
	
	d["pi"] = previous_input.to_dict() if previous_input else null
	d["li"] = last_input.to_dict() if last_input else null
	
	return d

func from_dict(d: Dictionary) -> void:
	x = d["x"]; y = d["y"]; velocity_x = d["vx"]; velocity_y = d["vy"]
	is_on_ground = d["g"]; facing = d["f"]; health = d["hp"]
	if d["ib"]: 
		if not input_buffer: input_buffer = InputBuffer.new()
		input_buffer.from_dict(d["ib"])
	action_state = d["as"]; frame_in_state = d["fis"]; jump_hold_frames = d["jhf"]
	jump_velocity_x = d["jvx"]; charge_frames = d["cf"]; charging_button = d["cb"]
	current_punch_charge = d["cpc"]; current_kick_charge = d["ckc"]
	last_attack_hit = d["lah"]; last_attack_blocked = d["lab"]
	hitstun_frames = d["hf"]; guardstun_frames = d["gf"]
	
	var cm_name = d["cm"]
	if cm_name == "": current_move = null
	else:
		var moves = MoveRegistry.get_moves()
		for m in moves:
			if m.name == cm_name:
				current_move = m
				break
				
	is_blocking_high = d["mbh"]; is_blocking_low = d["mbl"]; is_perfect_block = d["ipb"]
	is_attack_active = d["iaa"]; combo_count = d["cc"]; is_wall_bouncing = d["iwb"]
	chain_combos = d["chc"]; current_attack_strength = d["cas"]; current_attack_quality = d["caq"]
	frame_advantage = d["fa"]
	
	stamina_movement = d["sm"]; stamina_attack = d["sa"]; stamina_defense = d["sd"]
	exhaust_movement_frames = d["emf"]; exhaust_attack_frames = d["eaf"]; exhaust_defense_frames = d["edf"]
	guard_broken_modifier = d["gbm"]
	
	stun_meter = d["stm"]; stun_decay_timer = d["sdt"]; wakeup_into_dizzy = d["wid"]
	
	var hb = d["hb"]
	hurtbox = Rect2i(hb[0], hb[1], hb[2], hb[3])
	var pb = d["pb"]
	pushbox = Rect2i(pb[0], pb[1], pb[2], pb[3])
	
	active_hitboxes.clear()
	for rect in d["ahb"]:
		active_hitboxes.append(Rect2i(rect[0], rect[1], rect[2], rect[3]))
		
	if d["pi"]:
		if not previous_input: previous_input = PlayerInput.new()
		previous_input.from_dict(d["pi"])
	else:
		previous_input = null
		
	if d["li"]:
		if not last_input: last_input = PlayerInput.new()
		last_input.from_dict(d["li"])
	else:
		last_input = null
