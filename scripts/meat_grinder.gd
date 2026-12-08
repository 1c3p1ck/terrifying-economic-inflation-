extends Node3D

var is_grinding :bool = false
var current_player = null

@onready var grinder_sound: AudioStreamPlayer3D = $GrinderSound

const GRINDER_ON = preload("res://assets/sounds/electric-meat-grinder-ON.wav")
const GRINDER_OFF = preload("res://assets/sounds/electric-meat-grinder-OFF.wav")

@export_category("Voice Lines")
@export var idle_voice_lines: Array[AudioStream]
@export var grinding_voice_lines: Array[AudioStream]

@export var idle_voice_min_delay :float = 5.0
@export var idle_voice_max_delay :float = 15.0

@export var grinding_voice_min_delay :float = 2.5
@export var grinding_voice_max_delay :float = 6.0

#@onready var voice_player: AudioStreamPlayer3D = $VoicePlayer
@onready var voice_player: AudioStreamPlayer3D = $"../GrnderVoice"

var voice_timer :float = 0.0


func _ready() -> void:
	reset_voice_timer()

func _process(delta: float) -> void:
	handle_voice_lines(delta)
	
	if not is_grinding:
		return

	current_player.take_damage(10.0 * delta)
	
	#var blood_strength:float = 1.0 - (current_player.health / current_player.max_health)
	#current_player.set_blood_intensity(clamp(0.35 + blood_strength, 0.0, 1.0))

	if current_player.health <= 1.0:
		stop_grinder(current_player)
		return
	
	# Eventually:
	current_player.add_money(3.0 * delta)


func start_grinder(player) -> void:
	if is_grinding:
		return

	is_grinding = true
	current_player = player

	player.movement_locked = true
	
	reset_voice_timer()
	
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


func reset_voice_timer() -> void:
	if is_grinding:
		voice_timer = randf_range(
			grinding_voice_min_delay,
			grinding_voice_max_delay
		)
	else:
		voice_timer = randf_range(
			idle_voice_min_delay,
			idle_voice_max_delay
		)


func handle_voice_lines(delta: float) -> void:
	voice_timer -= delta

	if voice_timer > 0.0:
		return

	play_random_voice_line()
	reset_voice_timer()


func play_random_voice_line() -> void:
	var lines: Array[AudioStream]

	if is_grinding:
		lines = grinding_voice_lines
	else:
		lines = idle_voice_lines

	if lines.is_empty():
		return

	if voice_player.playing:
		return

	voice_player.stream = lines.pick_random()
	voice_player.play()
