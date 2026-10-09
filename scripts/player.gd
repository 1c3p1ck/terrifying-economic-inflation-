extends CharacterBody3D

var ui_locked :bool = false

var wordle_was_open :bool= false
@onready var wordle_panel: PanelContainer = $"../CanvasLayer/WordleWindow"

var health_regen_enabled :bool = true

@export_category("Movement")
@export var walk_speed := 1.75
@export var run_speed := 3.75
@export var time_to_run := 1.5
@export var acceleration := 10.0
@export var deceleration := 12.0


@export_category("Camera")
@export var mouse_sensitivity := 0.002


@onready var head: Node3D = $Head
@onready var animation_player: AnimationPlayer = $MaleEdited/AnimationPlayer

var move_time := 0.0
var current_speed := 0.0
var current_animation := ""

@export_category("Health")
@export var max_health := 100.0
@export var health_regen_per_second := 0.75
@export var minimum_speed_multiplier := 0.4

var health :float = 100.0

@onready var health_bar: ProgressBar = $"../CanvasLayer/HealthBar"
@onready var money_label: Label = $"../CanvasLayer/MoneyLabel"

@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay
@onready var interaction_label: Label = $"../CanvasLayer/InteractionLabel"
@onready var blood_overlay: TextureRect = $"../CanvasLayer/BloodOverlay"

var current_interactable = null
var movement_locked :bool = false


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#for anim_name in $MaleEdited/AnimationPlayer.get_animation_list():
		#print(anim_name)

	health = max_health
	health_bar.max_value = max_health
	health_bar.value = health
	
	update_money_label()


func _physics_process(delta):
	update_interaction()
	regenerate_health(delta)
	
	handle_gravity(delta)
	handle_movement(delta)
	update_animation()
	
	#print("velocity: ", velocity)
	move_and_slide()


func _unhandled_input(event):
	if event is InputEventMouseMotion and not movement_locked:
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
		wordle_was_open = wordle_panel.visible

		if wordle_was_open:
			wordle_panel.hide()
		
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		$"../CanvasLayer/Options".show()

	#if event.is_action_pressed("interact"):
		#try_interact()
	#if event.is_action_pressed("interact"):
		#start_interaction()
#
	#if event.is_action_released("interact"):
		#stop_interaction()
	if event.is_action_pressed("interact"):
		handle_interaction_pressed()

	if event.is_action_released("interact"):
		handle_interaction_released()


func regenerate_health(delta: float) -> void:
	if not health_regen_enabled:
		return
	
	if health < max_health:
		health += health_regen_per_second * delta
		health = min(health, max_health)

		health_bar.value = health
		
		update_blood_overlay()


func take_damage(amount: float) -> void:
	health -= amount
	health = max(health, 1.0)

	health_bar.value = health
	update_blood_overlay()


func get_health_speed_multiplier() -> float:
	var health_ratio := health / max_health

	return lerp(
		minimum_speed_multiplier,
		1.0,
		health_ratio
	)


#func show_blood_effect() -> void:
	#blood_overlay.modulate.a = 1.0
#
#
#func hide_blood_effect() -> void:
	#blood_overlay.modulate.a = 0.0


func update_blood_overlay() -> void:
	var missing_health_ratio := 1.0 - (health / max_health)
	blood_overlay.modulate.a = missing_health_ratio


func handle_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta


func try_interact() -> void:
	if not interaction_ray.is_colliding():
		return

	var object = interaction_ray.get_collider()

	if object.has_method("interact"):
		object.interact(self)


func start_interaction() -> void:
	if not interaction_ray.is_colliding():
		return

	var object = interaction_ray.get_collider()

	if object.has_method("start_interact"):
		current_interactable = object
		object.start_interact(self)


func stop_interaction() -> void:
	if current_interactable == null:
		return

	if current_interactable.has_method("stop_interact"):
		current_interactable.stop_interact(self)

	current_interactable = null


func update_interaction() -> void:
	interaction_label.hide()

	if not interaction_ray.is_colliding():
		return

	var object = interaction_ray.get_collider()

	if object == null or not is_instance_valid(object):
		return

	if object.has_method("interact"):
		interaction_label.show()

		if object.has_method("get_interaction_text"):
			interaction_label.text = "[E] " + object.get_interaction_text()
		elif "interaction_text" in object:
			interaction_label.text = "[E] " + object.interaction_text
		else:
			interaction_label.text = "[E] Interact"


func handle_interaction_pressed() -> void:
	if ui_locked:
		return
	
	if not interaction_ray.is_colliding():
		print("Ray hit nothing")
		return

	var object = interaction_ray.get_collider()
	print("Ray hit: ", object)

	if not object.has_method("interact"):
		print("Hit object has no interact()")
		return

	if object.hold_interaction:
		current_interactable = object
		object.start_interact(self)
	else:
		object.interact(self)


func handle_interaction_released() -> void:
	if current_interactable == null:
		return

	current_interactable.stop_interact(self)
	current_interactable = null


func handle_movement(delta):
	if movement_locked:
		velocity.x = 0.0
		velocity.z = 0.0
		move_time = 0.0
		return
	
	var input_dir := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)
	
	#print(input_dir)
	
	var direction := (
		transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	).normalized()

	if direction != Vector3.ZERO:
		# Count how long the player has been continuously moving
		move_time += delta

		# 0 = just started moving
		# 1 = reached running speed
		var speed_progress :float = clamp(move_time / time_to_run, 0.0, 1.0)

		var health_speed_multiplier := get_health_speed_multiplier()

		var target_speed = lerp(
			walk_speed,
			run_speed,
			speed_progress
		) * health_speed_multiplier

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


func add_money(amount: float) -> void:
	GameState.money += amount
	print("Money: ", GameState.money)
	update_money_label()


func update_money_label() -> void:
	money_label.text = "ω%.2f" % GameState.money


#func set_blood_intensity(value: float) -> void:
	#blood_overlay.modulate.a = clamp(value, 0.0, 1.0)
