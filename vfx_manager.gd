extends Node3D

var player: Node3D
var boss: Node3D
var cam_rig: Node3D
var lock_ring: MeshInstance3D
var phase2_aura: GPUParticles3D
var last_boss_hp: float = -1.0
var last_player_hp: float = -1.0
var last_player_stam: float = -1.0


func _ready() -> void:
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")
	boss = get_tree().get_first_node_in_group("boss")
	cam_rig = get_tree().get_first_node_in_group("camera_rig")
	_create_lock_ring()

	if player:
		player.stats_changed.connect(_on_player_stats)
	if boss:
		boss.hp_changed.connect(_on_boss_hp)


func _create_lock_ring() -> void:
	lock_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.05
	torus.outer_radius = 1.2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.35)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.78, 0.2)
	mat.emission_energy_multiplier = 3.5
	torus.material = mat
	lock_ring.mesh = torus
	lock_ring.visible = false
	add_child(lock_ring)


func _process(delta: float) -> void:
	if cam_rig and is_instance_valid(cam_rig) and cam_rig.get("locked_target") and is_instance_valid(cam_rig.locked_target):
		var target: Node3D = cam_rig.locked_target
		lock_ring.visible = true
		lock_ring.global_position = target.global_position + Vector3(0.0, 0.12, 0.0)
		lock_ring.rotation.y += 2.2 * delta
	else:
		lock_ring.visible = false


func _on_boss_hp(hp: float, _max_hp: float, phase: int) -> void:
	if last_boss_hp > 0.0 and hp < last_boss_hp and boss and is_instance_valid(boss):
		spawn_sparks(boss.global_position + Vector3(0.0, 1.3, 0.0), Color(1.0, 0.65, 0.15))
		if cam_rig and cam_rig.has_method("add_shake"):
			cam_rig.add_shake(0.18)
	last_boss_hp = hp

	if phase == 2 and not phase2_aura and boss and is_instance_valid(boss):
		phase2_aura = _make_spark_emitter(28, 0.8, Color(1.0, 0.25, 0.05), false)
		phase2_aura.position = Vector3(0.0, 1.0, 0.0)
		boss.add_child(phase2_aura)


func _on_player_stats(hp: float, _max_hp: float, stam: float, _max_stam: float, _estus: int) -> void:
	if player and is_instance_valid(player):
		if last_player_hp > 0.0 and hp < last_player_hp:
			spawn_sparks(player.global_position + Vector3(0.0, 1.0, 0.0), Color(0.95, 0.15, 0.1))
			if cam_rig and cam_rig.has_method("add_shake"):
				cam_rig.add_shake(0.32)
		elif last_player_stam > 0.0 and stam < last_player_stam - 8.0 and player.get("is_blocking"):
			spawn_sparks(player.global_position + Vector3(0.0, 1.1, 0.0), Color(0.4, 0.75, 1.0))
			if cam_rig and cam_rig.has_method("add_shake"):
				cam_rig.add_shake(0.14)
	last_player_hp = hp
	last_player_stam = stam


func spawn_sparks(pos: Vector3, col: Color) -> void:
	var p := _make_spark_emitter(18, 0.35, col, true)
	p.global_position = pos
	add_child(p)
	p.emitting = true
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid(p):
		p.queue_free()


func _make_spark_emitter(cnt: int, life: float, col: Color, one_shot: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = cnt
	p.lifetime = life
	p.one_shot = one_shot
	p.explosiveness = 0.95 if one_shot else 0.15
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0 if one_shot else 45.0
	pm.initial_velocity_min = 3.0 if one_shot else 1.2
	pm.initial_velocity_max = 7.5 if one_shot else 2.8
	pm.gravity = Vector3(0, -9.8 if one_shot else 2.0, 0)
	p.process_material = pm
	var mesh := SphereMesh.new()
	mesh.radius = 0.055
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 4.5
	mesh.material = mat
	p.draw_pass_1 = mesh
	return p
