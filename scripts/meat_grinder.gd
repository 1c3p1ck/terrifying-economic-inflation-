extends Node3D

var is_grinding :bool = false
var current_player = null

@onready var grinder_sound: AudioStreamPlayer3D = $GrinderSound

const GRINDER_ON = preload("res://assets/sounds/electric-meat-grinder-ON.wav")
const GRINDER_OFF = preload("res://assets/sounds/electric-meat-grinder-OFF.wav")


func _process(delta: float) -> void:
	if not is_grinding:
		return

	current_player.take_damage(10.0 * delta)
	
	#var blood_strength:float = 1.0 - (current_player.health / current_player.max_health)
	#current_player.set_blood_intensity(clamp(0.35 + blood_strength, 0.0, 1.0))

	if current_player.health <= 1.0:
		stop_grinder(current_player)
		return
	
	# Eventually:
	current_player.add_money(7.5 * delta)


func start_grinder(player) -> void:
	if is_grinding:
		return

	is_grinding = true
	current_player = player

	player.movement_locked = true
	
	grinder_sound.stop()
	grinder_sound.stream = GRINDER_ON
	grinder_sound.play()
	
	print("Grinding started! Locked: ", player.movement_locked)
	#player.show_blood_effect()


func stop_grinder(player) -> void:
	if not is_grinding:
		return

	is_grinding = false

	player.movement_locked = false
	current_player = null
	
	grinder_sound.stop()
	grinder_sound.stream = GRINDER_OFF
	grinder_sound.play()
	
	print("Grinding stopped! Locked: ", player.movement_locked)
	#player.hide_blood_effect()
# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.
#
#
# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass

#
#func interact(player) -> void:
	#start_grinder(player)


#func start_grinder(player) -> void:
	#print("grinding!")
	#player.take_damage(10.0)
