extends Area3D

signal item_hovered(item_name: String)
signal item_unhovered()
signal item_clicked(item_name: String)

@export var item_name :String = "Item"
@export var label_text: String
@export var hover_distance :float = 0.12
@export var hover_scale :float = 1.05

@onready var model: Node3D = $Model

var original_position: Vector3
var original_scale: Vector3
var tween: Tween

var is_selected :bool = false
var interaction_enabled :bool = true


func _ready():
	original_position = model.position
	original_scale = model.scale

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	$Label3D.text = label_text


func _on_mouse_entered():
	if not interaction_enabled:
		return
	
	item_hovered.emit(item_name)
	move_closer()


func _on_mouse_exited():
	if is_selected:
		return
	
	item_unhovered.emit()

	if is_selected:
		return

	retract()


func move_closer():
	if tween:
		tween.kill()

	var camera = get_viewport().get_camera_3d()

	var direction_to_camera = (
		camera.global_position - model.global_position
	).normalized()

	var local_direction = global_transform.basis.inverse() * direction_to_camera

	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	tween.parallel().tween_property(
		model,
		"position",
		original_position + local_direction * hover_distance,
		0.15
	)

	tween.parallel().tween_property(
		model,
		"scale",
		original_scale * hover_scale,
		0.15
	)


func retract():
	if tween:
		tween.kill()

	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)

	tween.parallel().tween_property(
		model,
		"position",
		original_position,
		0.15
	)

	tween.parallel().tween_property(
		model,
		"scale",
		original_scale,
		0.15
	)


func _on_input_event(
	_camera: Node,
	event: InputEvent,
	_event_position: Vector3,
	_normal: Vector3,
	_shape_idx: int
):
	if not interaction_enabled:
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			is_selected = true
			move_closer()
			item_clicked.emit(item_name, self)
