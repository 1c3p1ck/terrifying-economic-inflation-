extends CharacterBody3D

@export_category("Movement")
@export var walk_speed := 2.7
@export var run_speed := 6.0
@export var time_to_run := 2.5
@export var acceleration := 10.0
@export var deceleration := 12.0


@export_category("Camera")
@export var mouse_sensitivity := 0.002

@onready var head: Node3D = $Head
@onready var animation_player: AnimationPlayer = $MaleEdited/AnimationPlayer

var move_time := 0.0
var current_speed := 0.0
var current_animation := ""


func _ready():
	print("Mouse Sensitivity : ", GameSettings.mouse_sensitivity)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#for anim_name in $MaleEdited/AnimationPlayer.get_animation_list():
		#print(anim_name)


func _unhandled_input(event):
	if event is InputEventMouseMotion:
		# Left / right
		rotate_y(-event.relative.x * mouse_sensitivity)

		# Up / down
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(
			head.rotation.x,
			deg_to_rad(-85),
			deg_to_rad(85)
		)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta):
	handle_gravity(delta)
	handle_movement(delta)
	update_animation()
	
	#print("velocity: ", velocity)
	move_and_slide()


func handle_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta


func handle_movement(delta):
	var input_dir := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)
	
	print(input_dir)
	
	var direction := (
		transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	).normalized()

	if direction != Vector3.ZERO:
		# Count how long the player has been continuously moving
		move_time += delta

		# 0 = just started moving
		# 1 = reached running speed
		var speed_progress :float = clamp(move_time / time_to_run, 0.0, 1.0)

		var target_speed = lerp(
			walk_speed,
			run_speed,
			speed_progress
		)

		current_speed = move_toward(
			current_speed,
			target_speed,
			acceleration * delta
		)

		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed

	else:
		# Player stopped, so running buildup resets
		move_time = 0.0

		current_speed = move_toward(
			current_speed,
			0.0,
			deceleration * delta
		)

		var horizontal_velocity := Vector2(
			velocity.x,
			velocity.z
		)

		horizontal_velocity = horizontal_velocity.move_toward(
			Vector2.ZERO,
			deceleration * delta
		)

		velocity.x = horizontal_velocity.x
		velocity.z = horizontal_velocity.y


func update_animation():
	var horizontal_speed := Vector2(
		velocity.x,
		velocity.z
	).length()

	if horizontal_speed < 0.1:
		play_animation("HumanArmature|Man_Idle")

	elif move_time >= time_to_run:
		play_animation("HumanArmature|Man_Run")

	else:
		play_animation("HumanArmature|Man_Walk")


func play_animation(animation_name: String):
	if current_animation == animation_name:
		return

	current_animation = animation_name
	animation_player.play(animation_name)
