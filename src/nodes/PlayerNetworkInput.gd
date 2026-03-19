extends Node
class_name PlayerNetworkInput

@export var input_prefix: String = "p1_"

var current_input: Dictionary = {}

func _get_local_input() -> Dictionary:
	var dict = {}
	dict["up"] = Input.is_action_pressed(input_prefix + "up")
	dict["down"] = Input.is_action_pressed(input_prefix + "down")
	dict["left"] = Input.is_action_pressed(input_prefix + "left")
	dict["right"] = Input.is_action_pressed(input_prefix + "right")
	dict["punch"] = Input.is_action_pressed(input_prefix + "punch")
	dict["kick"] = Input.is_action_pressed(input_prefix + "kick")
	dict["special"] = Input.is_action_pressed(input_prefix + "special")
	return dict

func _network_preprocess(input: Dictionary) -> void:
	current_input = input
