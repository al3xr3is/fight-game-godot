class_name PlayerInput
extends Resource

@export var direction: int = 0
@export var punch: bool = false
@export var kick: bool = false
@export var special: bool = false

func to_dict() -> Dictionary:
	return {
		"d": direction,
		"p": punch,
		"k": kick,
		"s": special
	}

func from_dict(d: Dictionary) -> void:
	direction = d["d"]
	punch = d["p"]
	kick = d["k"]
	special = d["s"]
