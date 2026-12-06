extends Node3D


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_apply_pbr_materials()


func _make_noise_tex(seed_val: int, freq: float, noise_type: FastNoiseLite.NoiseType, as_normal: bool = false, bump: float = 8.0, tile: Vector3 = Vector3(1, 1, 1)) -> NoiseTexture2D:
	var fn := FastNoiseLite.new()
	fn.seed = seed_val
	fn.frequency = freq
	fn.noise_type = noise_type
	fn.fractal_octaves = 4
	var nt := NoiseTexture2D.new()
	nt.width = 512
	nt.height = 512
	nt.seamless = true
	nt.as_normal_map = as_normal
	if as_normal:
		nt.bump_strength = bump
	nt.noise = fn
	return nt


func _make_pbr(col: Color, metal: float, rough: float, seed_val: int, freq: float, ntype: FastNoiseLite.NoiseType, bump: float, uv_scale: Vector3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.albedo_texture = _make_noise_tex(seed_val, freq, ntype, false)
	m.normal_enabled = true
	m.normal_texture = _make_noise_tex(seed_val, freq, ntype, true, bump)
	m.normal_scale = 1.4
	m.roughness = rough
	m.roughness_texture = _make_noise_tex(seed_val + 77, freq * 1.3, ntype, false)
	m.metallic = metal
	m.uv1_scale = uv_scale
	m.uv1_triplanar = true
	return m


func _apply_pbr_materials() -> void:
	var stone_floor := _make_pbr(Color(0.22, 0.2, 0.22), 0.05, 0.9, 101, 0.045, FastNoiseLite.TYPE_CELLULAR, 12.0, Vector3(0.35, 0.35, 0.35))
	var stone_pillar := _make_pbr(Color(0.26, 0.24, 0.25), 0.08, 0.85, 202, 0.06, FastNoiseLite.TYPE_CELLULAR, 10.0, Vector3(0.5, 0.5, 0.5))
	var forged_steel := _make_pbr(Color(0.68, 0.72, 0.78), 0.9, 0.32, 303, 0.14, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 5.0, Vector3(2.0, 2.0, 2.0))
	var obsidian_armor := _make_pbr(Color(0.16, 0.14, 0.19), 0.85, 0.38, 404, 0.09, FastNoiseLite.TYPE_CELLULAR, 9.0, Vector3(1.5, 1.5, 1.5))
	var cloth_cape := _make_pbr(Color(0.55, 0.07, 0.09), 0.02, 0.92, 505, 0.25, FastNoiseLite.TYPE_PERLIN, 4.0, Vector3(4.0, 4.0, 4.0))

	var floor_mesh := get_node_or_null("../Floor/MeshInstance3D") as MeshInstance3D
	if floor_mesh:
		floor_mesh.material_override = stone_floor

	var gfx := get_node_or_null("../GraphicsSetup")
	if gfx:
		for mi in gfx.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh is CylinderMesh or mi.mesh is BoxMesh:
				mi.material_override = stone_pillar

	_retexture_rig("../Player/Visual/HumanRig", forged_steel, cloth_cape)
	_retexture_rig("../Boss/Visual/HumanRig", obsidian_armor, cloth_cape)


func _retexture_rig(rig_path: String, metal_mat: Material, cloth_mat: Material) -> void:
	var rig := get_node_or_null(rig_path)
	if not rig:
		return
	for mi in rig.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override is StandardMaterial3D and mi.material_override.emission_enabled:
			continue
		if mi.get_parent() and mi.get_parent().name == "CapePivot":
			mi.material_override = cloth_mat
		else:
			mi.material_override = metal_mat
