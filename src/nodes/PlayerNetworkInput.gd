extends Node
class_name PlayerNetworkInput

var current_input: Dictionary = {}

func _get_local_input() -> Dictionary:
	var dict = {}
	dict["up"] = Input.is_action_pressed("p1_up")
	dict["down"] = Input.is_action_pressed("p1_down")
	dict["left"] = Input.is_action_pressed("p1_left")
	dict["right"] = Input.is_action_pressed("p1_right")
	dict["punch"] = Input.is_action_pressed("p1_punch")
	dict["kick"] = Input.is_action_pressed("p1_kick")
	dict["special"] = Input.is_action_pressed("p1_special")
	return dict

func _network_preprocess(input: Dictionary) -> void:
	current_input = input
