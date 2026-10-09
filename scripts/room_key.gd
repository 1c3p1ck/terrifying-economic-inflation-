extends Node3D

func interact(player) -> void:
	GameState.has_room_key = true
	print("Room key collected!")
	queue_free()
