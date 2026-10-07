extends Area3D

@export var interaction_text :String
@export var hold_interaction :bool = false
@export var target: Node


func interact(player) -> void:
	print("InteractionArea interacted with")
	
	if target:
		print("Target is: ", target)
	
	if target and target.has_method("interact"):
		target.interact(player)
	else:
			print("No valid target/interact method")


func start_interact(player) -> void:
	if target and target.has_method("start_grinder"):
		target.start_grinder(player)


func stop_interact(player) -> void:
	if target and target.has_method("stop_grinder"):
		target.stop_grinder(player)


func get_interaction_text() -> String:
	if target and target.has_method("get_current_price"):
		return "%s\n_\nω%.2f" % [
			interaction_text,
			target.get_current_price()
		]

	return interaction_text
