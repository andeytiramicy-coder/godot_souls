extends Node3D

var mob_script := preload("res://enemy_mob.gd")
var bonfire_script := preload("res://bonfire_point.gd")

var mat_stone: StandardMaterial3D
var mat_obsidian: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_fire: StandardMaterial3D


func _ready() -> void:
	await get_tree().process_frame
	_init_mats()
	_build_castle_bridge_and_yard()
	_build_upper_gallery_and_throne()
	_populate_castle()


func _init_mats() -> void:
	mat_stone = _mat(Color(0.26, 0.24, 0.24), 0.12, 0.86)
	mat_obsidian = _mat(Color(0.1, 0.09, 0.14), 0.72, 0.34)
	mat_gold = _mat(Color(0.66, 0.5, 0.2), 0.9, 0.25)
	mat_fire = _mat(Color(1.0, 0.38, 0.07), 0.0, 0.4, Color(1.0, 0.42, 0.08), 4.5)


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


func _tower(pos: Vector3, w: float, h: float) -> void:
	_box(pos + Vector3(0, h * 0.5, 0), Vector3(w, h, w), mat_obsidian)
	_box(pos + Vector3(0, h + 0.35, 0), Vector3(w + 0.9, 0.7, w + 0.9), mat_stone)
	var d := w * 0.4
	for dx in [-d, d]:
		for dz in [-d, d]:
			_box(pos + Vector3(dx, h + 1.1, dz), Vector3(0.75, 1.0, 0.75), mat_obsidian)


func _build_castle_bridge_and_yard() -> void:
	# 1. Крепостной подъёмный мост над пропастью (X = +15 -> +42, Y = 0 -> +6.0м)
	_ramp(Vector3(15, 0.0, 0), Vector3(42, 6.0, 0), 8.2, mat_stone)
	_tower(Vector3(41, 6.0, -6.5), 4.0, 12.0)
	_tower(Vector3(41, 6.0, 6.5), 4.0, 12.0)

	# 2. Первый этаж Замка — Нижний Двор (X = +42 .. +76, Y = +6.0м)
	_box(Vector3(59, 4.5, 0), Vector3(34, 3.0, 40), mat_stone)
	_box(Vector3(59, 12.0, -20), Vector3(34, 12.0, 2.2), mat_obsidian)
	_box(Vector3(59, 12.0, 20), Vector3(34, 12.0, 2.2), mat_obsidian)
	for z in range(-18, 19, 4):
		_box(Vector3(42, 18.6, z), Vector3(2.2, 1.2, 1.8), mat_stone)


func _build_upper_gallery_and_throne() -> void:
	# 3. Две парадные боковые лестницы на Второй Ярус Замка (Y = +6.0 -> +11.0м)
	_ramp(Vector3(52, 6.0, -14), Vector3(72, 11.0, -14), 5.2, mat_stone)
	_ramp(Vector3(52, 6.0, 14), Vector3(72, 11.0, 14), 5.2, mat_stone)

	# 4. Второй этаж галереи с колоннами и мостиком над двором (Y = +11.0м)
	_box(Vector3(76, 10.5, -14), Vector3(12, 1.0, 10), mat_obsidian)
	_box(Vector3(76, 10.5, 14), Vector3(12, 1.0, 10), mat_obsidian)
	_box(Vector3(76, 10.5, 0), Vector3(8, 1.0, 18), mat_obsidian)

	# 5. Тронный Зал Повелителя Пепла (X = +76 .. +112, Y = +6.0м)
	_box(Vector3(94, 4.5, 0), Vector3(36, 3.0, 42), mat_obsidian)
	_box(Vector3(112, 14.0, 0), Vector3(2.6, 16.0, 42), mat_obsidian)
	_box(Vector3(94, 14.0, -21), Vector3(36, 16.0, 2.4), mat_obsidian)
	_box(Vector3(94, 14.0, 21), Vector3(36, 16.0, 2.4), mat_obsidian)
	_box(Vector3(94, 21.5, 0), Vector3(38, 1.2, 44), mat_obsidian)
	# Трон Повелителя Пепла и жаровни
	_box(Vector3(107, 8.2, 0), Vector3(2.4, 4.4, 4.0), mat_gold)
	_tower(Vector3(112, 6.0, -21), 5.0, 18.0)
	_tower(Vector3(112, 6.0, 21), 5.0, 18.0)

	for z in [-8.0, 8.0]:
		for x in [84.0, 96.0]:
			_box(Vector3(x, 13.5, z), Vector3(1.5, 15.0, 1.5), mat_stone)
			var f := MeshInstance3D.new()
			var sm := SphereMesh.new(); sm.radius = 0.36; sm.material = mat_fire
			f.mesh = sm; f.position = Vector3(x, 9.0, z)
			add_child(f)


func _populate_castle() -> void:
	var bf := Area3D.new()
	bf.set_script(bonfire_script)
	bf.bonfire_title = "Двор Замка Пепла"
	bf.position = Vector3(47.0, 6.0, 0.0)
	add_child(bf)

	for mdata in [
		[Vector3(58, 7.2, -4), "Гвардеец замка", 115.0, 22.0, 150, false],
		[Vector3(64, 7.2, 5), "Рыцарь-стражник", 130.0, 25.0, 175, false],
		[Vector3(76, 12.2, 0), "Капитан галереи", 155.0, 28.0, 230, true],
	]:
		var m := CharacterBody3D.new()
		m.set_script(mob_script)
		m.mob_name = mdata[1]; m.max_hp = mdata[2]; m.damage = mdata[3]; m.souls_reward = mdata[4]; m.is_elite = mdata[5]
		m.position = mdata[0]
		add_child(m)

	var main_boss := get_node_or_null("../Boss") as Node3D
	if main_boss:
		main_boss.position = Vector3(98.0, 7.8, 0.0)


func _process(_delta: float) -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if not p:
		return
	var gs := get_tree().get_first_node_in_group("game_state")
	if gs and p.global_position.x > 18.0 and abs(p.global_position.z) < 24.0:
		gs.enter_zone("МНОГОЭТАЖНЫЙ ЗАМОК ПЕПЛА" if p.global_position.x < 78.0 else "ТРОННЫЙ ЗАЛ ПОВЕЛИТЕЛЯ ПЕПЛА")
