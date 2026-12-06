extends CharacterBody3D

@export var mob_name: String = "Полый мечник"
@export var max_hp: float = 75.0
@export var move_speed: float = 3.4
@export var damage: float = 16.0
@export var souls_reward: int = 85
@export var is_elite: bool = false

var hp: float
var spawn_pos: Vector3
var is_attacking: bool = false
var player: Node3D
var visual: Node3D
var sword_pivot: Node3D
var hitbox: Area3D
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	add_to_group("boss")
	add_to_group("mob")
	hp = max_hp
	spawn_pos = global_position
	_build_body()
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")


func _build_body() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45; cap.height = 1.8
	col.shape = cap
	add_child(col)

	visual = Node3D.new()
	add_child(visual)
	var s := 1.18 if is_elite else 0.96
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.12, 0.16) if is_elite else Color(0.32, 0.28, 0.25)
	mat.metallic = 0.85 if is_elite else 0.25

	for part in [[Vector3(0.5, 0.65, 0.3), Vector3(0, 0.15, 0)], [Vector3(0.3, 0.3, 0.3), Vector3(0, 0.68, 0)],
			[Vector3(0.18, 0.6, 0.18), Vector3(-0.15, -0.45, 0)], [Vector3(0.18, 0.6, 0.18), Vector3(0.15, -0.45, 0)]]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = part[0] * s
		mi.mesh = bm; mi.position = part[1] * s; mi.material_override = mat
		visual.add_child(mi)

	sword_pivot = Node3D.new()
	sword_pivot.position = Vector3(0.42, 0.2, 0) * s
	visual.add_child(sword_pivot)

	var sm := MeshInstance3D.new()
	var sbox := BoxMesh.new(); sbox.size = Vector3(0.08, 0.08, 1.25 * s)
	sm.mesh = sbox; sm.position = Vector3(0, 0, -0.65 * s)
	sword_pivot.add_child(sm)

	hitbox = Area3D.new()
	hitbox.position = Vector3(0, 0, -0.75 * s)
	hitbox.monitoring = false
	var hcol := CollisionShape3D.new()
	var hbox := BoxShape3D.new(); hbox.size = Vector3(0.7, 0.7, 1.3)
	hcol.shape = hbox
	hitbox.add_child(hcol)
	hitbox.body_entered.connect(_on_hit_player)
	sword_pivot.add_child(hitbox)


func _physics_process(delta: float) -> void:
	if hp <= 0.0: return
	if not is_on_floor(): velocity.y -= gravity * delta
	if not player or not is_instance_valid(player): return

	var to_p := player.global_position - global_position
	var flat := Vector3(to_p.x, 0.0, to_p.z)
	var dist := flat.length()

	if not is_attacking:
		if dist < 14.0 and (global_position - spawn_pos).length() < 28.0:
			var dir := flat.normalized()
			visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), 9.0 * delta)
			if dist > 2.2:
				velocity.x = dir.x * move_speed
				velocity.z = dir.z * move_speed
			else:
				_swing_attack()
		else:
			var back := spawn_pos - global_position
			back.y = 0.0
			if back.length() > 1.2:
				var bdir := back.normalized()
				velocity.x = bdir.x * (move_speed * 0.6)
				velocity.z = bdir.z * (move_speed * 0.6)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
				velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
	move_and_slide()


func _swing_attack() -> void:
	is_attacking = true
	velocity.x = 0.0; velocity.z = 0.0
	var tw := create_tween()
	tw.tween_property(sword_pivot, "rotation:x", 1.1, 0.35)
	await tw.finished
	if hp <= 0.0: return
	hitbox.monitoring = true
	var sw := create_tween()
	sw.tween_property(sword_pivot, "rotation:x", -1.2, 0.16)
	await sw.finished
	hitbox.monitoring = false
	sword_pivot.rotation = Vector3.ZERO
	await get_tree().create_timer(0.55).timeout
	is_attacking = false


func take_damage(amount: float) -> void:
	if hp <= 0.0: return
	hp -= amount
	if hp <= 0.0:
		var gs := get_tree().get_first_node_in_group("game_state")
		if gs and gs.has_method("add_souls"):
			gs.add_souls(souls_reward)
		queue_free()


func _on_hit_player(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage, global_position)
