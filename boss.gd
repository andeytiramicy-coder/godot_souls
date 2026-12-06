extends CharacterBody3D

signal hp_changed(hp: float, max_hp: float, phase: int)
signal boss_died

@export var max_hp: float = 320.0
@export var move_speed: float = 3.8

var hp: float = max_hp
var phase: int = 1
var is_busy: bool = false
var target: Node3D = null
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var visual: Node3D = $Visual
@onready var weapon_pivot: Node3D = $Visual/WeaponPivot
@onready var hitbox: Area3D = $Visual/WeaponPivot/Hitbox
@onready var body_mesh: MeshInstance3D = $Visual/BodyMesh


func _ready() -> void:
	add_to_group("boss")
	hitbox.monitoring = false
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	await get_tree().process_frame
	target = get_tree().get_first_node_in_group("player")
	hp_changed.emit(hp, max_hp, phase)


func _physics_process(delta: float) -> void:
	if hp <= 0.0 or not target:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta

	var to_player := target.global_position - global_position
	var flat_dir := Vector3(to_player.x, 0.0, to_player.z)
	var dist := flat_dir.length()

	if not is_busy:
		if dist > 0.1:
			var dir := flat_dir.normalized()
			visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), 7.0 * delta)
			var spd := move_speed * (1.28 if phase == 2 else 1.0)
			velocity.x = dir.x * spd
			velocity.z = dir.z * spd
		if dist <= 3.2:
			_choose_melee_attack()
		elif dist > 7.5 and randf() < 0.025:
			_dash_attack(flat_dir.normalized())

	move_and_slide()


func _choose_melee_attack() -> void:
	if randf() < 0.45:
		_spin_attack()
	else:
		_slam_attack()


func _slam_attack() -> void:
	is_busy = true
	velocity.x = 0.0
	velocity.z = 0.0
	var windup := 0.45 if phase == 2 else 0.65
	var tw := create_tween()
	tw.tween_property(weapon_pivot, "rotation:x", 1.2, windup)
	await tw.finished
	if hp <= 0.0: return
	hitbox.monitoring = true
	var swing := create_tween()
	swing.tween_property(weapon_pivot, "rotation:x", -1.4, 0.18)
	await swing.finished
	hitbox.monitoring = false
	await get_tree().create_timer(0.45 if phase == 2 else 0.65).timeout
	weapon_pivot.rotation = Vector3.ZERO
	is_busy = false


func _spin_attack() -> void:
	is_busy = true
	velocity.x = 0.0
	velocity.z = 0.0
	var tw := create_tween()
	tw.tween_property(weapon_pivot, "rotation:y", -1.5, 0.55)
	await tw.finished
	if hp <= 0.0: return
	hitbox.monitoring = true
	var spin := create_tween()
	spin.tween_property(visual, "rotation:y", visual.rotation.y + TAU, 0.35)
	await spin.finished
	hitbox.monitoring = false
	weapon_pivot.rotation = Vector3.ZERO
	await get_tree().create_timer(0.55).timeout
	is_busy = false


func _dash_attack(dir: Vector3) -> void:
	is_busy = true
	velocity = Vector3.ZERO
	var tw := create_tween()
	tw.tween_property(visual, "position:y", 0.35, 0.35)
	await tw.finished
	if hp <= 0.0: return
	visual.position.y = 0.0
	hitbox.monitoring = true
	velocity.x = dir.x * 16.0
	velocity.z = dir.z * 16.0
	await get_tree().create_timer(0.32).timeout
	velocity.x = 0.0
	velocity.z = 0.0
	hitbox.monitoring = false
	await get_tree().create_timer(0.5).timeout
	is_busy = false


func take_damage(amount: float) -> void:
	if hp <= 0.0:
		return
	hp = max(0.0, hp - amount)
	if phase == 1 and hp <= max_hp * 0.5:
		phase = 2
		if body_mesh and body_mesh.material_override is StandardMaterial3D:
			body_mesh.material_override.emission_enabled = true
			body_mesh.material_override.emission = Color(1.0, 0.25, 0.0)
	hp_changed.emit(hp, max_hp, phase)
	if hp <= 0.0:
		hitbox.monitoring = false
		boss_died.emit()
		queue_free()


func _on_hitbox_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		var dmg := 34.0 if phase == 2 else 24.0
		body.take_damage(dmg, global_position)
