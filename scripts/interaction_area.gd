extends Area3D

@export var interaction_text :String
@export var hold_interaction :bool = false
@export var target: Node


func interact(player) -> void:
	if target and target.has_method("interact"):
		target.interact(player)


func start_interact(player) -> void:
	if target and target.has_method("start_grinder"):
		target.start_grinder(player)


func stop_interact(player) -> void:
	if target and target.has_method("stop_grinder"):
		target.stop_grinder(player)
