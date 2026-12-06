extends Node3D

var mob_script := preload("res://enemy_mob.gd")
var bonfire_script := preload("res://bonfire_point.gd")

var mat_brick: StandardMaterial3D
var mat_dark: StandardMaterial3D
var mat_torch: StandardMaterial3D


func _ready() -> void:
	await get_tree().process_frame
	_init_mats()
	_build_upper_and_lower_dungeon()
	_build_pit_bridges_and_torches()
	_populate_dungeon()


func _init_mats() -> void:
	mat_brick = _mat(Color(0.21, 0.2, 0.22), 0.1, 0.9)
	mat_dark = _mat(Color(0.11, 0.11, 0.13), 0.22, 0.85)
	mat_torch = _mat(Color(1.0, 0.42, 0.08), 0.0, 0.4, Color(1.0, 0.45, 0.1), 4.5)


func _mat(col: Color, metal: float, rough: float, emit: Color = Color.BLACK, epwr: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.metallic = metal; m.roughness = rough
	if epwr > 0.0:
		m.emission_enabled = true; m.emission = emit; m.emission_energy_multiplier = epwr
	return m


func _box(pos: Vector3, sz: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos; sb.rotation_degrees = rot_deg
	add_child(sb)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz; cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz; bm.material = mat; mi.mesh = bm
	sb.add_child(mi)
	return sb


func _ramp(start_p: Vector3, end_p: Vector3, width: float, mat: Material) -> void:
	var diff := end_p - start_p
	var dist := diff.length()
	var mid := (start_p + end_p) * 0.5 + Vector3(0, -1.0, 0)
	var yaw := rad_to_deg(atan2(-diff.x, -diff.z))
	var pitch := rad_to_deg(asin(clampf(diff.y / maxf(0.01, dist), -0.95, 0.95)))
	_box(mid, Vector3(width, 2.0, dist + 1.2), mat, Vector3(pitch, yaw, 0))


func _build_upper_and_lower_dungeon() -> void:
	# Лестница вниз из Храма Огня (Z = -15 -> -28, Y = 0 -> -3.0м)
	_ramp(Vector3(0, 0.0, -15), Vector3(0, -3.0, -28), 7.6, mat_brick)
	# Верхний ярус подземелья (Y = -3.0м, Z = -28 .. -44)
	_box(Vector3(0, -4.5, -36), Vector3(24, 3.0, 16), mat_brick)

	# Второй спуск вниз на нижний ярус с провалами (Z = -44 -> -54, Y = -3.0 -> -6.0м)
	_ramp(Vector3(-6, -3.0, -44), Vector3(-6, -6.0, -54), 5.6, mat_dark)
	_ramp(Vector3(6, -3.0, -44), Vector3(6, -6.0, -54), 5.6, mat_dark)

	# Нижний ярус с ямами-провалами (Y = -6.0м, Z = -54 .. -78): разделён на островки и узкие мостки
	_box(Vector3(-8, -7.5, -60), Vector3(10, 3.0, 12), mat_brick)
	_box(Vector3(8, -7.5, -60), Vector3(10, 3.0, 12), mat_brick)
	_box(Vector3(0, -7.5, -73), Vector3(14, 3.0, 10), mat_brick)

	# Глубокий зал Железного Голема (Y = -6.0м, Z = -78 .. -112)
	_box(Vector3(0, -7.5, -95), Vector3(36, 3.0, 34), mat_dark)
	# Высокие подземные стены и потолок-свод вдоль всего подземелья
	_box(Vector3(-18, -1.0, -64), Vector3(2.4, 13.0, 96), mat_dark)
	_box(Vector3(18, -1.0, -64), Vector3(2.4, 13.0, 96), mat_dark)
	_box(Vector3(0, -1.0, -112), Vector3(38, 13.0, 2.4), mat_dark)
	_box(Vector3(0, 5.5, -64), Vector3(38, 1.2, 96), mat_brick)


func _build_pit_bridges_and_torches() -> void:
	# Узкие каменные мостки над смертельными провалами (Y = -6.0м)
	_box(Vector3(0, -6.3, -60), Vector3(6.2, 0.6, 2.6), mat_dark)
	_box(Vector3(-5, -6.3, -67), Vector3(2.5, 0.6, 8.0), mat_dark)
	_box(Vector3(5, -6.3, -67), Vector3(2.5, 0.6, 8.0), mat_dark)

	# Настенные факелы вдоль всего подземелья
	for z in [-32.0, -48.0, -64.0, -82.0, -98.0]:
		for side in [-16.4, 16.4]:
			var f := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.28; sm.material = mat_torch
			f.mesh = sm; f.position = Vector3(side, -2.5 if z > -50 else -3.5, z)
			add_child(f)


func _populate_dungeon() -> void:
	var bf := Area3D.new()
	bf.set_script(bonfire_script)
	bf.bonfire_title = "Глубины Подземелья"
	bf.position = Vector3(0.0, -3.0, -35.0)
	add_child(bf)

	for mdata in [
		[Vector3(-7, -4.8, -60), "Тюремщик подземелья", 90.0, 19.0, 120, false],
		[Vector3(7, -4.8, -60), "Костяной палач", 105.0, 22.0, 140, false],
		[Vector3(0, -4.8, -73), "Страж провала", 135.0, 26.0, 185, true],
	]:
		var m := CharacterBody3D.new()
		m.set_script(mob_script)
		m.mob_name = mdata[1]; m.max_hp = mdata[2]; m.damage = mdata[3]; m.souls_reward = mdata[4]; m.is_elite = mdata[5]
		m.position = mdata[0]
		add_child(m)

	var tpl := get_node_or_null("../Boss")
	if tpl:
		var golem := tpl.duplicate()
		golem.position = Vector3(0.0, -4.2, -98.0)
		golem.max_hp = 310.0
		golem.move_speed = 3.2
		add_child(golem)
		var bm := golem.get_node_or_null("Visual/BodyMesh") as MeshInstance3D
		if bm:
			var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.45, 0.52, 0.6); mat.metallic = 0.85
			bm.material_override = mat
		golem.boss_died.connect(func():
			var gs := get_tree().get_first_node_in_group("game_state")
			if gs: gs.mark_boss_killed("golem", 500)
		)


func _process(_delta: float) -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if not p:
		return
	var gs := get_tree().get_first_node_in_group("game_state")
	if gs and p.global_position.z < -18.0 and abs(p.global_position.x) < 20.0:
		gs.enter_zone("МНОГОЯРУСНОЕ ПОДЗЕМЕЛЬЕ ПРОВАЛОВ")
	if p.global_position.y < -13.0:
		p.global_position = gs.last_bonfire_pos if gs else Vector3(0, 1.2, 6)
		if p.has_method("take_damage"):
			p.take_damage(999.0, p.global_position)
