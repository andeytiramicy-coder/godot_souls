extends Node3D

@export var mouse_sensitivity: float = 0.0025
@export var follow_speed: float = 12.0
@export var min_pitch: float = -1.1
@export var max_pitch: float = 0.45

var yaw: float = 0.0
var pitch: float = -0.35
var locked_target: Node3D = null
var shake_strength: float = 0.0
var player: Node3D = null

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D


func _ready() -> void:
	add_to_group("camera_rig")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and not locked_target:
		yaw -= event.relative.x * mouse_sensitivity
		pitch = clamp(pitch - event.relative.y * mouse_sensitivity, min_pitch, max_pitch)
	elif Input.is_action_just_pressed("lock_on"):
		_toggle_lock_on()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		var mode := Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		Input.set_mouse_mode(mode)


func _toggle_lock_on() -> void:
	if locked_target and is_instance_valid(locked_target):
		locked_target = null
		return
	var boss := get_tree().get_first_node_in_group("boss")
	if boss and is_instance_valid(boss):
		locked_target = boss


func _process(delta: float) -> void:
	if player and is_instance_valid(player):
		var target_pos := player.global_position + Vector3(0.0, 1.5, 0.0)
		global_position = global_position.lerp(target_pos, follow_speed * delta)

	if locked_target:
		if not is_instance_valid(locked_target):
			locked_target = null
		else:
			var to_boss := (locked_target.global_position + Vector3(0.0, 1.2, 0.0)) - global_position
			var target_yaw := atan2(-to_boss.x, -to_boss.z)
			yaw = lerp_angle(yaw, target_yaw, 10.0 * delta)
			pitch = lerp(pitch, -0.25, 8.0 * delta)

	rotation = Vector3(pitch, yaw, 0.0)

	if shake_strength > 0.001:
		camera.h_offset = randf_range(-shake_strength, shake_strength)
		camera.v_offset = randf_range(-shake_strength, shake_strength)
		shake_strength = move_toward(shake_strength, 0.0, 2.5 * delta)
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func add_shake(amount: float = 0.25) -> void:
	shake_strength = max(shake_strength, amount)
