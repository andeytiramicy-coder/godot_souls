extends Node3D

var mat_brick: StandardMaterial3D
var mat_obsidian_pbr: StandardMaterial3D
var mat_rock: StandardMaterial3D
var mat_bark: StandardMaterial3D


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_build_pbr_library()
	_setup_dark_souls_sky()
	_fix_all_steps_and_colliders()
	_retexture_entire_architecture()
	_build_natural_cliffs_and_trees()
	_add_brazier_lights()


func _noise_tex(seed_v: int, freq: float, ntype: FastNoiseLite.NoiseType, as_norm: bool = false, bump: float = 10.0) -> NoiseTexture2D:
	var fn := FastNoiseLite.new()
	fn.seed = seed_v
	fn.frequency = freq
	fn.noise_type = ntype
	fn.fractal_octaves = 5
	var nt := NoiseTexture2D.new()
	nt.width = 512
	nt.height = 512
	nt.seamless = true
	nt.as_normal_map = as_norm
	if as_norm:
		nt.bump_strength = bump
	nt.noise = fn
	return nt


func _make_rich_mat(col: Color, metal: float, rough: float, seed_v: int, freq: float, ntype: FastNoiseLite.NoiseType, bump: float, scale: Vector3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.albedo_texture = _noise_tex(seed_v, freq, ntype, false)
	m.normal_enabled = true
	m.normal_texture = _noise_tex(seed_v, freq, ntype, true, bump)
	m.normal_scale = 1.65
	m.roughness = rough
	m.roughness_texture = _noise_tex(seed_v + 33, freq * 1.4, ntype, false)
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = scale
	return m


func _build_pbr_library() -> void:
	mat_brick = _make_rich_mat(Color(0.28, 0.25, 0.24), 0.08, 0.88, 11, 0.07, FastNoiseLite.TYPE_CELLULAR, 14.0, Vector3(0.35, 0.35, 0.35))
	mat_obsidian_pbr = _make_rich_mat(Color(0.14, 0.12, 0.17), 0.78, 0.34, 22, 0.09, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 11.0, Vector3(0.45, 0.45, 0.45))
	mat_rock = _make_rich_mat(Color(0.19, 0.17, 0.18), 0.04, 0.94, 33, 0.05, FastNoiseLite.TYPE_PERLIN, 16.0, Vector3(0.22, 0.22, 0.22))
	mat_bark = _make_rich_mat(Color(0.16, 0.13, 0.11), 0.0, 0.96, 44, 0.18, FastNoiseLite.TYPE_PERLIN, 12.0, Vector3(0.8, 0.8, 0.8))


func _setup_dark_souls_sky() -> void:
	var we := get_node_or_null("../WorldEnvironment") as WorldEnvironment
	if not we or not we.environment:
		return
	var env := we.environment
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.05, 0.03, 0.06)
	sky_mat.sky_horizon_color = Color(0.32, 0.12, 0.07)
	sky_mat.ground_bottom_color = Color(0.04, 0.03, 0.04)
	sky_mat.ground_horizon_color = Color(0.18, 0.08, 0.06)
	sky_mat.sun_angle_max = 18.0
	sky_mat.sun_curve = 0.08
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.65
	env.fog_light_color = Color(0.22, 0.11, 0.08)
	env.fog_density = 0.011


func _fix_all_steps_and_colliders() -> void:
	var player := get_node_or_null("../Player") as CharacterBody3D
	if player:
		player.floor_max_angle = deg_to_rad(52.0)
		player.floor_snap_length = 0.35

	for node_name in ["WorldBuilder", "ArchitectureBuilder"]:
		var root := get_node_or_null("../" + node_name)
		if not root:
			continue
		for sb in root.find_children("*", "StaticBody3D", true, false):
			for child in sb.get_children():
				if child is CollisionShape3D and child.shape is BoxShape3D:
					var sz: Vector3 = child.shape.size
					if sz.y <= 0.9 and sz.x > 4.0 and sz.z > 4.0:
						sb.position.y = -sz.y * 0.5 + 0.015


func _retexture_entire_architecture() -> void:
	for node_name in ["WorldBuilder", "ArchitectureBuilder"]:
		var root := get_node_or_null("../" + node_name)
		if not root:
			continue
		for mi in root.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh is BoxMesh or mi.mesh is CylinderMesh:
				var cur_mat: Material = mi.mesh.material if mi.mesh.material else mi.material_override
				if cur_mat is StandardMaterial3D:
					if cur_mat.emission_enabled:
						continue
					if cur_mat.albedo_color.r < 0.13 and cur_mat.metallic > 0.4:
						mi.material_override = mat_obsidian_pbr
					else:
						mi.material_override = mat_brick


func _build_natural_cliffs_and_trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in range(64):
		var ang := i * TAU / 64.0
		var dist := rng.randf_range(92.0, 108.0)
		var pos := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist - 30.0)
		_spawn_rock_cluster(pos, rng.randf_range(4.0, 9.5), rng)

	for spot in [Vector3(-28, 0, -28), Vector3(28, 0, -28), Vector3(-28, 0, 22), Vector3(28, 0, 22),
			Vector3(-52, 0, -42), Vector3(52, 0, -42), Vector3(-48, 0, 26), Vector3(48, 0, 26)]:
		_spawn_rock_cluster(spot, rng.randf_range(3.5, 6.5), rng)

	for tpos in [Vector3(-14, 0, -18), Vector3(15, 0, -22), Vector3(-22, 0, 12), Vector3(24, 0, -11),
			Vector3(-62, 0, -22), Vector3(-58, 0, 20), Vector3(60, 0, -24), Vector3(62, 0, 22),
			Vector3(-16, 0, -52), Vector3(17, 0, -54)]:
		_spawn_dead_tree(tpos, rng)


func _spawn_rock_cluster(center: Vector3, scale_r: float, rng: RandomNumberGenerator) -> void:
	for k in range(3):
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radial_segments = 7
		sm.rings = 5
		sm.radius = scale_r * rng.randf_range(0.55, 1.0)
		sm.height = sm.radius * rng.randf_range(1.4, 2.4)
		mi.mesh = sm
		mi.material_override = mat_rock
		mi.position = center + Vector3(rng.randf_range(-3.0, 3.0), sm.height * 0.32, rng.randf_range(-3.0, 3.0))
		mi.rotation_degrees = Vector3(rng.randf_range(-18, 18), rng.randf_range(0, 360), rng.randf_range(-18, 18))
		add_child(mi)


func _spawn_dead_tree(pos: Vector3, rng: RandomNumberGenerator) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)
	var trunk := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14; cm.bottom_radius = 0.42; cm.height = 5.2; cm.radial_segments = 7
	trunk.mesh = cm; trunk.material_override = mat_bark; trunk.position.y = 2.5
	trunk.rotation_degrees = Vector3(rng.randf_range(-8, 8), rng.randf_range(0, 360), rng.randf_range(-8, 8))
	tree.add_child(trunk)
	for b in range(3):
		var br := MeshInstance3D.new()
		var bcm := CylinderMesh.new()
		bcm.top_radius = 0.04; bcm.bottom_radius = 0.13; bcm.height = 2.6; bcm.radial_segments = 6
		br.mesh = bcm; br.material_override = mat_bark
		br.position = Vector3(0, 3.8 + b * 0.4, 0)
		br.rotation_degrees = Vector3(rng.randf_range(28, 52), b * 120.0 + rng.randf_range(-20, 20), 0)
		tree.add_child(br)


func _add_brazier_lights() -> void:
	var idx := 0
	for node_name in ["WorldBuilder", "ArchitectureBuilder"]:
		var root := get_node_or_null("../" + node_name)
		if not root:
			continue
		for mi in root.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh is SphereMesh and mi.mesh.material is StandardMaterial3D and mi.mesh.material.emission_enabled:
				idx += 1
				if idx % 2 == 1:
					var l := OmniLight3D.new()
					l.light_color = Color(1.0, 0.45, 0.12)
					l.light_energy = 2.6
					l.omni_range = 11.0
					l.position = mi.global_position + Vector3(0, 0.6, 0)
					add_child(l)
