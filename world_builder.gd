extends Node3D

var mob_script := preload("res://enemy_mob.gd")
var bonfire_script := preload("res://bonfire_point.gd")
var boss_script := preload("res://boss.gd")
var zone_areas: Array[Dictionary] = []
var player: Node3D


func _ready() -> void:
	await get_tree().process_frame
	_expand_ground()
	_build_roads_and_walls()
	_build_regions()
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = Vector3(0.0, 1.2, 6.0)


func _expand_ground() -> void:
	var fl := get_node_or_null("../Floor")
	if fl:
		var col := fl.get_node_or_null("CollisionShape3D") as CollisionShape3D
		var mi := fl.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if col and col.shape is BoxShape3D: col.shape.size = Vector3(240, 1, 240)
		if mi and mi.mesh is BoxMesh: mi.mesh.size = Vector3(240, 1, 240)


func _box(pos: Vector3, sz: Vector3, col: Color, emit: Color = Color.BLACK) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	add_child(sb)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz; cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz
	var mat := StandardMaterial3D.new(); mat.albedo_color = col; mat.roughness = 0.85
	if emit != Color.BLACK:
		mat.emission_enabled = true; mat.emission = emit; mat.emission_energy_multiplier = 2.5
	bm.material = mat; mi.mesh = bm
	sb.add_child(mi)


func _build_roads_and_walls() -> void:
	var road_col := Color(0.28, 0.25, 0.22)
	var wall_col := Color(0.15, 0.14, 0.16)
	# Дороги к 3 регионам: Север, Запад, Восток
	_box(Vector3(0, 0.02, -38), Vector3(7, 0.05, 65), road_col)
	_box(Vector3(-38, 0.02, 0), Vector3(65, 0.05, 7), road_col)
	_box(Vector3(38, 0.02, 0), Vector3(65, 0.05, 7), road_col)
	# Внешний периметр мира
	_box(Vector3(0, 4, -105), Vector3(210, 8, 3), wall_col)
	_box(Vector3(0, 4, 32), Vector3(210, 8, 3), wall_col)
	_box(Vector3(-105, 4, -36), Vector3(3, 8, 140), wall_col)
	_box(Vector3(105, 4, -36), Vector3(3, 8, 140), wall_col)


func _build_regions() -> void:
	# 1. Центральный Храм Огня
	_spawn_bonfire(Vector3(0, 0, 0), "Храм Огня")
	zone_areas.append({"name": "ХРАМ ОГНЯ", "center": Vector3(0, 0, 0), "radius": 24.0})

	# 2. Северный Бастион (Босс: Железный Голем)
	_build_arena_gate(Vector3(0, 0, -56), false)
	_spawn_bonfire(Vector3(6, 0, -48), "Предместье Бастиона")
	_spawn_mob(Vector3(-4, 1.2, -32), "Страж Бастиона", 80, 16, 90, false)
	_spawn_mob(Vector3(4, 1.2, -40), "Железный воин", 110, 22, 130, true)
	_spawn_region_boss(Vector3(0, 1.8, -78), "golem", 280.0, 3.2, Color(0.45, 0.5, 0.58), 400)
	zone_areas.append({"name": "СЕВЕРНЫЙ БАСТИОН", "center": Vector3(0, 0, -72), "radius": 28.0})

	# 3. Западные Руины Пепла (Босс: Ведьма Бездны)
	_build_arena_gate(Vector3(-56, 0, 0), true)
	_spawn_bonfire(Vector3(-48, 0, 6), "Разрушенный Собор")
	_spawn_mob(Vector3(-32, 1.2, -3), "Полый сектант", 75, 18, 95, false)
	_spawn_mob(Vector3(-42, 1.2, 4), "Рыцарь Бездны", 120, 24, 150, true)
	_spawn_region_boss(Vector3(-78, 1.8, 0), "witch", 320.0, 4.4, Color(0.45, 0.12, 0.65), 550)
	zone_areas.append({"name": "ЗАПАДНЫЕ РУИНЫ БЕЗДНЫ", "center": Vector3(-72, 0, 0), "radius": 28.0})

	# 4. Восточная Цитадель Пепла (Босс: Повелитель Пепла)
	_build_arena_gate(Vector3(56, 0, 0), true)
	_spawn_bonfire(Vector3(48, 0, -6), "Тронный Мост")
	_spawn_mob(Vector3(34, 1.2, 3), "Пепельный мечник", 95, 20, 120, false)
	_spawn_mob(Vector3(44, 1.2, -4), "Черный рыцарь", 145, 28, 190, true)
	var main_boss := get_node_or_null("../Boss")
	if main_boss: main_boss.global_position = Vector3(78, 1.8, 0)
	zone_areas.append({"name": "ВОСТОЧНАЯ ЦИТАДЕЛЬ ПЕПЛА", "center": Vector3(72, 0, 0), "radius": 28.0})


func _build_arena_gate(pos: Vector3, rotated: bool) -> void:
	var p1 := pos + (Vector3(0, 3.5, -5.5) if rotated else Vector3(-5.5, 3.5, 0))
	var p2 := pos + (Vector3(0, 3.5, 5.5) if rotated else Vector3(5.5, 3.5, 0))
	_box(p1, Vector3(1.6, 7.0, 1.6), Color(0.2, 0.18, 0.18))
	_box(p2, Vector3(1.6, 7.0, 1.6), Color(0.2, 0.18, 0.18))
	var top_sz := Vector3(1.8, 1.2, 12.6) if rotated else Vector3(12.6, 1.2, 1.8)
	_box(pos + Vector3(0, 7.2, 0), top_sz, Color(0.25, 0.22, 0.2), Color(1.0, 0.45, 0.1))


func _spawn_bonfire(pos: Vector3, title: String) -> void:
	var bf := Area3D.new()
	bf.set_script(bonfire_script)
	bf.bonfire_title = title
	bf.position = pos
	add_child(bf)


func _spawn_mob(pos: Vector3, mname: String, mhp: float, dmg: float, reward: int, elite: bool) -> void:
	var m := CharacterBody3D.new()
	m.set_script(mob_script)
	m.mob_name = mname; m.max_hp = mhp; m.damage = dmg; m.souls_reward = reward; m.is_elite = elite
	m.position = pos
	add_child(m)


func _spawn_region_boss(pos: Vector3, boss_id: String, bhp: float, bspd: float, col: Color, reward: int) -> void:
	var template := get_node_or_null("../Boss")
	if not template: return
	var b := template.duplicate()
	b.position = pos
	b.max_hp = bhp
	b.move_speed = bspd
	add_child(b)
	var bm := b.get_node_or_null("Visual/BodyMesh") as MeshInstance3D
	if bm:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col; mat.metallic = 0.85
		bm.material_override = mat
	b.boss_died.connect(func():
		var gs := get_tree().get_first_node_in_group("game_state")
		if gs: gs.mark_boss_killed(boss_id, reward)
	)


func _process(_delta: float) -> void:
	if not player or not is_instance_valid(player): return
	var gs := get_tree().get_first_node_in_group("game_state")
	if not gs: return
	for z in zone_areas:
		if player.global_position.distance_to(z["center"]) <= z["radius"]:
			gs.enter_zone(z["name"])
			return
