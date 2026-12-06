extends Node3D

var mob_script := preload("res://enemy_mob.gd")
var bonfire_script := preload("res://bonfire_point.gd")

var mat_soil: StandardMaterial3D
var mat_bark: StandardMaterial3D
var mat_leaves: StandardMaterial3D
var mat_moss_rock: StandardMaterial3D
var chest_pos := Vector3(-19.0, 0.0, 66.0)
var chest_opened := false


func _ready() -> void:
	await get_tree().process_frame
	_init_mats()
	_build_forest_terrain()
	_build_dense_woods()
	_populate_forest()


func _init_mats() -> void:
	mat_soil = _mat(Color(0.14, 0.16, 0.11), 0.02, 0.96)
	mat_bark = _mat(Color(0.13, 0.1, 0.08), 0.0, 0.95)
	mat_leaves = _mat(Color(0.08, 0.16, 0.09), 0.0, 0.9)
	mat_moss_rock = _mat(Color(0.18, 0.23, 0.18), 0.05, 0.92)


func _mat(col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.metallic = metal; m.roughness = rough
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


func _build_forest_terrain() -> void:
	# Основная лесная чаща на Юге (Z = +15 .. +88)
	_box(Vector3(0, -1.5, 51), Vector3(54, 3.0, 74), mat_soil)
	# Неровные холмы и овраги внутри леса
	for hill in [
		[Vector3(-14, -0.8, 36), Vector3(16, 1.6, 18), Vector3(0, 15, -4)],
		[Vector3(15, -0.7, 48), Vector3(18, 1.8, 20), Vector3(3, -20, 0)],
		[Vector3(-12, -0.6, 68), Vector3(20, 2.0, 18), Vector3(-3, 10, 4)],
		[Vector3(12, -0.8, 74), Vector3(16, 1.5, 16), Vector3(0, 0, -4)],
	]:
		_box(hill[0], hill[1], mat_soil, hill[2])


func _build_dense_woods() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	# 48 густых деревьев с корнями и темными кронами
	for i in range(48):
		var x := rng.randf_range(-24.0, 24.0)
		var z := rng.randf_range(20.0, 84.0)
		# Оставляем извилистую тропу свободной
		var path_x := sin(z * 0.11) * 6.5
		if abs(x - path_x) < 3.4:
			continue
		if Vector3(x, 0, z).distance_to(chest_pos) < 3.5:
			continue
		_spawn_forest_tree(Vector3(x, 0.0, z), rng)

	# Поваленные брёвна и замшелые валуны
	for log_spot in [Vector3(-4, 0.35, 32), Vector3(5, 0.35, 52), Vector3(-6, 0.35, 72)]:
		var trunk := _box(log_spot, Vector3(0.7, 0.7, 5.5), mat_bark, Vector3(0, rng.randf_range(25, 145), 0))
		trunk.position.y = 0.3

	for r in range(18):
		var rx := rng.randf_range(-23.0, 23.0)
		var rz := rng.randf_range(22.0, 82.0)
		if abs(rx - sin(rz * 0.11) * 6.5) < 3.0:
			continue
		var rock := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radial_segments = 7; sm.rings = 5
		sm.radius = rng.randf_range(0.9, 2.2); sm.height = sm.radius * 1.2
		rock.mesh = sm; rock.material_override = mat_moss_rock
		rock.position = Vector3(rx, sm.radius * 0.4, rz)
		add_child(rock)


func _spawn_forest_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var h := rng.randf_range(6.5, 11.0)
	var rad := rng.randf_range(0.32, 0.58)
	var sb := StaticBody3D.new()
	sb.position = pos + Vector3(0, h * 0.5, 0)
	add_child(sb)
	var cs := CollisionShape3D.new(); var cyl := CylinderShape3D.new(); cyl.radius = rad; cyl.height = h; cs.shape = cyl
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var cm := CylinderMesh.new()
	cm.top_radius = rad * 0.55; cm.bottom_radius = rad * 1.25; cm.height = h; cm.radial_segments = 8
	cm.material = mat_bark; mi.mesh = cm
	sb.add_child(mi)

	# Тёмная раскидистая крона
	for c in range(2):
		var crown := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radial_segments = 8; sm.rings = 6
		sm.radius = rng.randf_range(2.2, 3.6); sm.height = sm.radius * 1.15
		sm.material = mat_leaves; crown.mesh = sm
		crown.position = Vector3(rng.randf_range(-0.9, 0.9), h * 0.45 + c * 1.1, rng.randf_range(-0.9, 0.9))
		sb.add_child(crown)


func _populate_forest() -> void:
	# Лесной костер в глубине рощи
	var bf := Area3D.new()
	bf.set_script(bonfire_script)
	bf.bonfire_title = "Заросшая Чаща"
	bf.position = Vector3(4.0, 0.0, 58.0)
	add_child(bf)

	# Сундук в тайнике леса
	_box(chest_pos + Vector3(0, 0.4, 0), Vector3(1.2, 0.8, 0.8), mat_bark)
	var lid := _box(chest_pos + Vector3(0, 0.82, 0), Vector3(1.25, 0.14, 0.85), mat_moss_rock)
	lid.name = "ForestChestLid"

	# Патрульные лесные упыри и древний страж леса
	for mdata in [
		[Vector3(-3, 1.2, 28), "Лесной упырь", 75.0, 16.0, 90, false],
		[Vector3(6, 1.2, 42), "Дикий сектант", 85.0, 18.0, 105, false],
		[Vector3(-8, 1.2, 62), "Охотник чащи", 95.0, 21.0, 125, false],
		[Vector3(2, 1.2, 78), "Древний хранитель леса", 160.0, 28.0, 260, true],
	]:
		var m := CharacterBody3D.new()
		m.set_script(mob_script)
		m.mob_name = mdata[0] if false else mdata[1]
		m.max_hp = mdata[2]; m.damage = mdata[3]; m.souls_reward = mdata[4]; m.is_elite = mdata[5]
		m.position = mdata[0]
		add_child(m)


func _process(_delta: float) -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if not p:
		return
	var gs := get_tree().get_first_node_in_group("game_state")
	if gs and p.global_position.z > 18.0 and abs(p.global_position.x) < 28.0:
		gs.enter_zone("ПРОКЛЯТЫЙ ТЁМНЫЙ ЛЕС")
	if not chest_opened and p.global_position.distance_to(chest_pos) < 2.3:
		chest_opened = true
		if gs:
			gs.add_souls(400)
		var hud := get_tree().get_first_node_in_group("rpg_hud")
		if hud and hud.has_method("_show_zone_banner"):
			hud._show_zone_banner("Тайник Леса: +400 душ!")
