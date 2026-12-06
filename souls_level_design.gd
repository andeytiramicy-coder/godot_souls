extends Node3D

const FOG_GATE_SHADER := """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

void fragment() {
    float t = TIME * 1.4;
    float wave1 = sin(UV.x * 14.0 + t) * cos(UV.y * 9.0 - t * 0.8);
    float wave2 = sin(UV.x * 26.0 - t * 1.5 + UV.y * 12.0);
    float edge = smoothstep(0.0, 0.25, UV.x) * smoothstep(1.0, 0.75, UV.x) * smoothstep(0.0, 0.2, UV.y);
    float mist = clamp(0.45 + wave1 * 0.28 + wave2 * 0.18, 0.0, 1.0) * edge;
    ALBEDO = mix(vec3(0.85, 0.78, 0.65), vec3(1.0, 0.88, 0.55), wave1 * 0.5 + 0.5);
    ALPHA = mist * 0.68;
}
"""

var mat_stone: StandardMaterial3D
var mat_trim: StandardMaterial3D
var mat_obsidian: StandardMaterial3D


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_init_mats()
	_replace_flat_floor_with_abyss()
	_build_multi_level_bridges_and_platforms()
	_elevate_regions_and_entities()
	_build_gothic_roofs_and_statues()
	_spawn_fog_gates()


func _init_mats() -> void:
	mat_stone = _pbr(Color(0.25, 0.23, 0.23), 0.08, 0.88, 51, 0.06, 13.0)
	mat_trim = _pbr(Color(0.16, 0.15, 0.17), 0.22, 0.82, 62, 0.08, 10.0)
	mat_obsidian = _pbr(Color(0.11, 0.1, 0.15), 0.75, 0.35, 73, 0.09, 11.0)


func _pbr(col: Color, metal: float, rough: float, seed_v: int, freq: float, bump: float) -> StandardMaterial3D:
	var fn := FastNoiseLite.new()
	fn.seed = seed_v; fn.frequency = freq; fn.noise_type = FastNoiseLite.TYPE_CELLULAR; fn.fractal_octaves = 4
	var nt := NoiseTexture2D.new()
	nt.width = 256; nt.height = 256; nt.seamless = true; nt.as_normal_map = true; nt.bump_strength = bump; nt.noise = fn
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.metallic = metal; m.roughness = rough
	m.normal_enabled = true; m.normal_texture = nt; m.normal_scale = 1.4
	m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3(0.35, 0.35, 0.35)
	return m


func _solid_box(pos: Vector3, sz: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos; sb.rotation_degrees = rot_deg
	add_child(sb)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz; cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz; bm.material = mat; mi.mesh = bm
	sb.add_child(mi)
	return sb


func _replace_flat_floor_with_abyss() -> void:
	# Сжимаем базовый Floor только под центральный Храм Огня, оставляя бездну вокруг
	var fl := get_node_or_null("../Floor")
	if fl:
		var cs := fl.get_node_or_null("CollisionShape3D") as CollisionShape3D
		var mi := fl.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if cs and cs.shape is BoxShape3D: cs.shape.size = Vector3(30, 6, 30)
		if mi and mi.mesh is BoxMesh: mi.mesh.size = Vector3(30, 6, 30)
		fl.position.y = -3.0

	# Убираем старые плоские дороги из WorldBuilder
	var wb := get_node_or_null("../WorldBuilder")
	if wb:
		for sb in wb.find_children("*", "StaticBody3D", true, false):
			for c in sb.get_children():
				if c is CollisionShape3D and c.shape is BoxShape3D and c.shape.size.y < 0.2:
					sb.queue_free()

func _build_bridge(start_p: Vector3, end_p: Vector3, width: float, mat: Material) -> void:
	var diff := end_p - start_p
	var dist := diff.length()
	var mid := (start_p + end_p) * 0.5
	var yaw := rad_to_deg(atan2(-diff.x, -diff.z))
	var pitch := rad_to_deg(asin(clampf(diff.y / max(0.01, dist), -0.95, 0.95)))

	# Полотно моста/пандуса с толстым каменным основанием над пропастью
	_solid_box(mid + Vector3(0, -1.5, 0), Vector3(width, 3.0, dist + 1.2), mat, Vector3(pitch, yaw, 0))

	# Каменные перила и столбики вдоль моста
	var steps := int(dist / 6.0)
	for i in range(steps + 1):
		var t: float = float(i) / maxf(1.0, float(steps))
		var p := start_p.lerp(end_p, t)
		var right := Vector3(cos(deg_to_rad(yaw)), 0, -sin(deg_to_rad(yaw)))
		for side: float in [-1.0, 1.0]:
			var rail_p: Vector3 = p + right * (width * 0.46 * side)
			_solid_box(rail_p + Vector3(0, 0.55, 0), Vector3(0.45, 1.1, 0.45), mat_trim)
			if i < steps:
				var next_p: Vector3 = start_p.lerp(end_p, float(i + 1) / float(steps)) + right * (width * 0.46 * side)
				var r_mid := (rail_p + next_p) * 0.5 + Vector3(0, 0.85, 0)
				_solid_box(r_mid, Vector3(0.28, 0.28, rail_p.distance_to(next_p)), mat_trim, Vector3(pitch, yaw, 0))


func _build_multi_level_bridges_and_platforms() -> void:
	# 1. Северный Бастион (+4.5м) — каменный массив над бездной и мост-подъём
	_solid_box(Vector3(0, 1.5, -74), Vector3(42, 6.0, 40), mat_stone)
	_build_bridge(Vector3(0, 0.0, -15), Vector3(0, 4.5, -54), 7.6, mat_stone)

	# 2. Западный Собор Бездны (-4.0м) — глубокая каменная чаша и спуск в ущелье
	_solid_box(Vector3(-74, -7.0, 0), Vector3(40, 6.0, 42), mat_stone)
	_build_bridge(Vector3(-15, 0.0, 0), Vector3(-54, -4.0, 0), 7.6, mat_stone)

	# 3. Восточная Цитадель Пепла (+7.0м) — высокая обсидиановая скала и крутой мост
	_solid_box(Vector3(74, 4.0, 0), Vector3(42, 6.0, 44), mat_obsidian)
	_build_bridge(Vector3(15, 0.0, 0), Vector3(54, 7.0, 0), 8.2, mat_obsidian)

func _shift_region_nodes(root: Node, predicate: Callable, dy: float) -> void:
	if not root:
		return
	for child in root.get_children():
		if child is Node3D and predicate.call(child.position):
			child.position.y += dy


func _elevate_regions_and_entities() -> void:
	var north := func(p: Vector3) -> bool: return p.z < -42.0
	var west := func(p: Vector3) -> bool: return p.x < -42.0
	var east := func(p: Vector3) -> bool: return p.x > 42.0

	for node_name in ["ArchitectureBuilder", "WorldBuilder", "WorldPolish"]:
		var r := get_node_or_null("../" + node_name)
		_shift_region_nodes(r, north, 4.5)
		_shift_region_nodes(r, west, -4.0)
		_shift_region_nodes(r, east, 7.0)

	var main_boss := get_node_or_null("../Boss") as Node3D
	if main_boss:
		main_boss.position.y += 7.0

	var wb := get_node_or_null("../WorldBuilder")
	if wb and wb.get("zone_areas"):
		for z in wb.zone_areas:
			var c: Vector3 = z["center"]
			if c.z < -42.0: c.y += 4.5
			elif c.x < -42.0: c.y -= 4.0
			elif c.x > 42.0: c.y += 7.0
			z["center"] = c

	# Если игрок упал в бездну (Y < -14), возвращаем к последнему костру
	var player := get_node_or_null("../Player") as Node3D
	if player:
		set_process(true)


func _process(_delta: float) -> void:
	var player := get_node_or_null("../Player") as Node3D
	if player and player.global_position.y < -14.0:
		var gs := get_tree().get_first_node_in_group("game_state")
		player.global_position = gs.last_bonfire_pos if gs else Vector3(0, 1.2, 6)
		if player.has_method("take_damage"):
			player.take_damage(999.0, player.global_position)


func _build_gothic_roofs_and_statues() -> void:
	# Крытые готические своды над Западным Собором (-4.0м) и Восточной Цитаделью (+7.0м)
	_solid_box(Vector3(-81, 8.2, 0), Vector3(22, 0.8, 36), mat_trim)
	_solid_box(Vector3(74, 19.5, 0), Vector3(38, 1.0, 40), mat_obsidian)

	# Статуи рыцарей на постаментах по краям мостов
	for s_pos in [
		Vector3(-4.5, 0.0, -14.5), Vector3(4.5, 0.0, -14.5),
		Vector3(-14.5, 0.0, -4.5), Vector3(-14.5, 0.0, 4.5),
		Vector3(14.5, 0.0, -4.5), Vector3(14.5, 0.0, 4.5),
	]:
		_spawn_knight_statue(s_pos)


func _spawn_knight_statue(pos: Vector3) -> void:
	_solid_box(pos + Vector3(0, 0.7, 0), Vector3(1.5, 1.4, 1.5), mat_trim)
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new(); cap.radius = 0.36; cap.height = 1.65; cap.material = mat_stone
	body.mesh = cap; body.position = pos + Vector3(0, 2.2, 0)
	add_child(body)
	var helm := MeshInstance3D.new()
	var sph := SphereMesh.new(); sph.radius = 0.26; sph.material = mat_stone
	helm.mesh = sph; helm.position = pos + Vector3(0, 3.15, 0)
	add_child(helm)
	var sword := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.08, 1.9, 0.16); bm.material = mat_trim
	sword.mesh = bm; sword.position = pos + Vector3(0, 2.35, 0.35)
	add_child(sword)


func _spawn_fog_gates() -> void:
	var sh := Shader.new()
	sh.code = FOG_GATE_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh

	for gate in [
		[Vector3(0, 7.8, -56), 0.0],
		[Vector3(-56, -0.7, 0), 90.0],
		[Vector3(56, 10.3, 0), 90.0],
	]:
		var wall := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(9.4, 6.4)
		wall.mesh = qm
		wall.material_override = mat
		wall.position = gate[0]
		wall.rotation_degrees.y = gate[1]
		add_child(wall)
