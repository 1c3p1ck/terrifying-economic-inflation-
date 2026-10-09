extends Node3D

@export var open_angle :float = 90.0
@export var open_time :float = 0.5

@onready var hinge: Node3D = $Hinge

var is_open :bool = false
var is_moving :bool = false
var closed_rotation_y: float


func _ready() -> void:
	closed_rotation_y = rotation.y


func interact(player) -> void:
	if is_open or is_moving:
		return

	if not GameState.has_room_key:
		print("The door is locked.")
		get_parent().display_message("The door is locked.")
		return

	open_door()


func open_door() -> void:
	is_moving = true

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		hinge,
		"rotation:y",
		closed_rotation_y + deg_to_rad(open_angle),
		open_time
	)

	await tween.finished

	is_open = true
	is_moving = false
	
	$"../Floor/Door2Mesh".disabled = true
