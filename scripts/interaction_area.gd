extends Area3D

@export var interaction_text :String
@export var target: Node

func interact(player) -> void:
	if target and target.has_method("start_grinder"):
		target.start_grinder(player)
