extends Node3D

func interact(player) -> void:
	if GameState.wordle_uses_remaining <= 0:
		print("No Wordle attempts remaining.")
		return

	var market = get_tree().current_scene

	if market.has_method("open_wordle"):
		market.open_wordle()
