class_name MoveDefinition
extends Resource

## Define as propriedades técnicas de um movimento em GDScript.

@export var name: String = ""
@export var priority: int = 0
@export var startup: int = 0
@export var active: int = 0
@export var recovery: int = 0
@export var damage: int = 0
@export var hitstun: int = 0
@export var chip_damage: int = 0
@export var attack_level: String = "MID" # HIGH, LOW, MID, OVERHEAD

@export var cancel_on_hit: Array = []
@export var cancel_on_block: Array = []
@export var can_cancel_into: Array = []

@export var hitboxes: Array = [] # Array de dicionários/recursos de hitbox
