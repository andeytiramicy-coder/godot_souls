extends Node3D

var mob_script := preload("res://enemy_mob.gd")
var bonfire_script := preload("res://bonfire_point.gd")

var mat_wall: StandardMaterial3D
var mat_floor: StandardMaterial3D
var mat_trim: StandardMaterial3D
var mat_gold: StandardMaterial3D
var chests: Array[Dictionary] = []

# Карта лабиринта 9x9 (каждая клетка = 5x5 метров): '#' стена, '.' коридор, 'E' вход/выход
const GRID := [
	"#########",
	"#...#...#",
	"#.#.#.#.#",
	"#.#...#.#",
	"E.#####.E",
	"#...#...#",
	"###.#.###",
	"#...#...#",
	"#########",
]


func _ready() -> void:
	await get_tree().process_frame
	_init_mats()
	_build_maze()
	_build_witch_crypt()
	_populate_maze()


func _init_mats() -> void:
	mat_wall = _mat(Color(0.18, 0.21, 0.18), 0.1, 0.9)
	mat_floor = _mat(Color(0.13, 0.14, 0.13), 0.08, 0.92)
	mat_trim = _mat(Color(0.24, 0.22, 0.25), 0.2, 0.85)
	mat_gold = _mat(Color(0.7, 0.55, 0.2), 0.9, 0.25)


func _mat(col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.metallic = metal; m.roughness = rough
	return m


func _box(pos: Vector3, sz: Vector3, mat: Material) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	add_child(sb)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz; cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz; bm.material = mat; mi.mesh = bm
	sb.add_child(mi)
	return sb


func _build_maze() -> void:
	# Основание лабиринта (X = -15 .. -60, Z = -22.5 .. +22.5)
	_box(Vector3(-37.5, -1.5, 0.0), Vector3(46.0, 3.0, 46.0), mat_floor)
	var cell := 5.0
	for gz in range(GRID.size()):
		var row: String = GRID[gz]
		for gx in range(row.length()):
			if row[gx] == "#":
				var wx := -17.5 - gx * cell
				var wz := (gz - 4) * cell
				_box(Vector3(wx, 3.25, wz), Vector3(cell, 6.5, cell), mat_wall)
				_box(Vector3(wx, 6.7, wz), Vector3(cell + 0.2, 0.4, cell + 0.2), mat_trim)


func _build_witch_crypt() -> void:
	# Тайный Склеп Ведьмы Бездны сразу за западным выходом из лабиринта (X = -60 .. -96)
	_box(Vector3(-78.0, -1.5, 0.0), Vector3(36.0, 3.0, 36.0), mat_floor)
	_box(Vector3(-96.0, 4.5, 0.0), Vector3(2.4, 9.0, 36.0), mat_trim)
	_box(Vector3(-78.0, 4.5, -18.0), Vector3(36.0, 9.0, 2.4), mat_trim)
	_box(Vector3(-78.0, 4.5, 18.0), Vector3(36.0, 9.0, 2.4), mat_trim)
	for z in [-10.0, 10.0]:
		for x in [-68.0, -84.0]:
			_box(Vector3(x, 4.0, z), Vector3(1.4, 8.0, 1.4), mat_wall)


func _spawn_chest(pos: Vector3, kind: String, val: float, msg: String) -> void:
	_box(pos + Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 0.75), mat_trim)
	_box(pos + Vector3(0, 0.82, 0), Vector3(1.16, 0.14, 0.82), mat_gold)
	chests.append({"pos": pos, "kind": kind, "val": val, "msg": msg, "opened": false})


func _populate_maze() -> void:
	# Костер перед входом в Склеп за лабиринтом
	var bf := Area3D.new()
	bf.set_script(bonfire_script)
	bf.bonfire_title = "Выход из Лабиринта"
	bf.position = Vector3(-63.0, 0.0, 6.0)
	add_child(bf)

	# Два сундука в тупиках лабиринта
	_spawn_chest(Vector3(-22.5, 0.0, 15.0), "souls", 500, "Тайник Лабиринта: +500 душ!")
	_spawn_chest(Vector3(-52.5, 0.0, 15.0), "weapon", 15.0, "Клинок Лабиринта: +15 к урону!")

	# Засады скелетов в коридорах лабиринта
	for mdata in [
		[Vector3(-22.5, 1.2, -15.0), "Скелет-страж лабиринта", 85.0, 18.0, 110, false],
		[Vector3(-37.5, 1.2, -5.0), "Слепой мечник", 95.0, 21.0, 130, false],
		[Vector3(-52.5, 1.2, -15.0), "Тёмный палач", 130.0, 25.0, 180, true],
	]:
		var m := CharacterBody3D.new()
		m.set_script(mob_script)
		m.mob_name = mdata[1]; m.max_hp = mdata[2]; m.damage = mdata[3]; m.souls_reward = mdata[4]; m.is_elite = mdata[5]
		m.position = mdata[0]
		add_child(m)

	# Босс: Ведьма Бездны в глубине Склепа
	var tpl := get_node_or_null("../Boss")
	if tpl:
		var witch := tpl.duplicate()
		witch.position = Vector3(-84.0, 1.8, 0.0)
		witch.max_hp = 340.0
		witch.move_speed = 4.4
		add_child(witch)
		var bm := witch.get_node_or_null("Visual/BodyMesh") as MeshInstance3D
		if bm:
			var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.5, 0.14, 0.72); mat.metallic = 0.85
			bm.material_override = mat
		witch.boss_died.connect(func():
			var gs := get_tree().get_first_node_in_group("game_state")
			if gs: gs.mark_boss_killed("witch", 650)
		)


func _process(_delta: float) -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if not p:
		return
	var gs := get_tree().get_first_node_in_group("game_state")
	if gs and p.global_position.x < -16.0 and abs(p.global_position.z) < 24.0:
		gs.enter_zone("КАМЕННЫЙ ЛАБИРИНТ БЕЗДНЫ" if p.global_position.x > -60.0 else "СКЛЕП ВЕДЬМЫ БЕЗДНЫ")
	for ch in chests:
		if not ch["opened"] and p.global_position.distance_to(ch["pos"]) < 2.2:
			ch["opened"] = true
			if gs:
				if ch["kind"] == "souls": gs.add_souls(int(ch["val"]))
				elif ch["kind"] == "weapon": gs.weapon_bonus += float(ch["val"])
			var hud := get_tree().get_first_node_in_group("rpg_hud")
			if hud and hud.has_method("_show_zone_banner"):
				hud._show_zone_banner(ch["msg"])
