extends Node

var bgm_volume:float = 15.0
var sfx_volume:float = 75.0
var ambience_volume:float = 75.0
var mouse_sensitivity:float = 0.002


func set_bus_volume(bus_name: String, value: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		push_warning("Audio bus not found: " + bus_name)
		return

	if value <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)

		var max_value := 100.0

		if bus_name == "BGM":
			max_value = 20.0

		AudioServer.set_bus_volume_db(
			bus_index,
			linear_to_db(value / max_value)
		)
