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

func to_dict() -> Dictionary:
	return {
		"i": id, "oi": owner_id, "a": active, "x": x, "y": y,
		"vx": velocity_x, "vy": velocity_y, "f": facing,
		"ah": [active_hitbox.position.x, active_hitbox.position.y, active_hitbox.size.x, active_hitbox.size.y] if active_hitbox else [],
		"dmg": damage, "pf": push_force, "h": hitstun, "b": blockstun,
		"sd": stun_damage, "hst": hitstop, "tf": total_frames, "n": name
	}

func from_dict(d: Dictionary) -> void:
	id = d["i"]; owner_id = d["oi"]; active = d["a"]; x = d["x"]; y = d["y"]
	velocity_x = d["vx"]; velocity_y = d["vy"]; facing = d["f"]
	
	if d["ah"].size() == 4:
		active_hitbox = Rect2i(d["ah"][0], d["ah"][1], d["ah"][2], d["ah"][3])
		
	damage = d["dmg"]; push_force = d["pf"]; hitstun = d["h"]; blockstun = d["b"]
	stun_damage = d["sd"]; hitstop = d["hst"]; total_frames = d["tf"]; name = d["n"]
