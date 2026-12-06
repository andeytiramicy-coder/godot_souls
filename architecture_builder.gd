extends Node3D

var citadel_script := preload("res://citadel_builder.gd")
var mat_stone: StandardMaterial3D
var mat_dark: StandardMaterial3D
var mat_obsidian: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_fire: StandardMaterial3D


func _ready() -> void:
	await get_tree().process_frame
	_init_materials()
	_build_firelink_rotunda()
	_build_north_bastion()
	_build_west_cathedral()
	var cb := Node3D.new()
	cb.set_script(citadel_script)
	add_child(cb)
	cb.build_east_and_roads(self, mat_dark, mat_obsidian, mat_gold, mat_fire)


func _init_materials() -> void:
	mat_stone = _make_mat(Color(0.24, 0.22, 0.23), 0.1, 0.88)
	mat_dark = _make_mat(Color(0.15, 0.14, 0.16), 0.18, 0.85)
	mat_obsidian = _make_mat(Color(0.09, 0.08, 0.11), 0.65, 0.35)
	mat_gold = _make_mat(Color(0.55, 0.44, 0.22), 0.85, 0.3)
	mat_fire = _make_mat(Color(1.0, 0.35, 0.06), 0.0, 0.5, Color(1.0, 0.4, 0.08), 4.5)


func _make_mat(col: Color, metal: float, rough: float, emit: Color = Color.BLACK, emit_pwr: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col; m.metallic = metal; m.roughness = rough
	if emit_pwr > 0.0:
		m.emission_enabled = true; m.emission = emit; m.emission_energy_multiplier = emit_pwr
	return m


func _wall(pos: Vector3, sz: Vector3, mat: Material, rot_y: float = 0.0) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos; sb.rotation_degrees.y = rot_y
	add_child(sb)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz; cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz; bm.material = mat; mi.mesh = bm
	sb.add_child(mi)


func _pillar(pos: Vector3, rad: float, h: float, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos + Vector3(0, h * 0.5, 0)
	add_child(sb)
	var cs := CollisionShape3D.new(); var cyl_s := CylinderShape3D.new(); cyl_s.radius = rad; cyl_s.height = h; cs.shape = cyl_s
	sb.add_child(cs)
	var mi := MeshInstance3D.new(); var cm := CylinderMesh.new()
	cm.top_radius = rad * 0.92; cm.bottom_radius = rad; cm.height = h; cm.material = mat; mi.mesh = cm
	sb.add_child(mi)
	_wall(pos + Vector3(0, 0.3, 0), Vector3(rad * 2.5, 0.6, rad * 2.5), mat_dark)
	_wall(pos + Vector3(0, h - 0.3, 0), Vector3(rad * 2.5, 0.6, rad * 2.5), mat_dark)


func _tower(pos: Vector3, w: float, h: float, mat: Material) -> void:
	_wall(pos + Vector3(0, h * 0.5, 0), Vector3(w, h, w), mat)
	_wall(pos + Vector3(0, h + 0.3, 0), Vector3(w + 0.8, 0.6, w + 0.8), mat_dark)
	var off := w * 0.42
	for dx in [-off, off]:
		for dz in [-off, off]:
			_wall(pos + Vector3(dx, h + 1.0, dz), Vector3(0.7, 0.9, 0.7), mat)


func _build_firelink_rotunda() -> void:
	_wall(Vector3(0, 0.1, 0), Vector3(24, 0.2, 24), mat_dark)
	for i in range(12):
		var ang := i * TAU / 12.0
		if abs(cos(ang)) > 0.95 or abs(sin(ang)) > 0.95: continue
		_pillar(Vector3(cos(ang) * 11.5, 0.2, sin(ang) * 11.5), 0.65, 7.5, mat_stone)
	for i in range(16):
		var ang := i * TAU / 16.0
		_wall(Vector3(cos(ang) * 11.5, 8.0, sin(ang) * 11.5), Vector3(4.8, 0.8, 1.4), mat_dark, -rad_to_deg(ang))


func _build_north_bastion() -> void:
	var cz := -74.0
	_wall(Vector3(0, 0.15, cz), Vector3(36, 0.3, 34), mat_dark)
	_wall(Vector3(0, 4.5, cz - 17), Vector3(38, 9.0, 2.2), mat_stone)
	_wall(Vector3(-18, 4.5, cz), Vector3(2.2, 9.0, 34), mat_stone)
	_wall(Vector3(18, 4.5, cz), Vector3(2.2, 9.0, 34), mat_stone)
	for x in range(-16, 17, 4):
		_wall(Vector3(x, 9.6, cz - 17), Vector3(1.6, 1.2, 2.4), mat_dark)
	_tower(Vector3(-18.5, 0, cz - 17.5), 4.2, 13.0, mat_stone)
	_tower(Vector3(18.5, 0, cz - 17.5), 4.2, 13.0, mat_stone)
	_tower(Vector3(-18.5, 0, cz + 16.5), 3.8, 11.0, mat_stone)
	_tower(Vector3(18.5, 0, cz + 16.5), 3.8, 11.0, mat_stone)


func _build_west_cathedral() -> void:
	var cx := -74.0
	_wall(Vector3(cx, 0.15, 0), Vector3(34, 0.3, 36), mat_dark)
	_wall(Vector3(cx - 17, 6.0, 0), Vector3(2.4, 12.0, 34), mat_stone)
	_wall(Vector3(cx - 17, 13.5, 0), Vector3(2.6, 3.0, 14), mat_dark)
	for z in [-14, -7, 7, 14]:
		_pillar(Vector3(cx - 11, 0.3, z), 0.75, 10.5, mat_stone)
		_pillar(Vector3(cx - 3, 0.3, z), 0.75, 10.5, mat_stone)
		_wall(Vector3(cx - 7, 11.0, z), Vector3(9.5, 0.7, 1.2), mat_dark)
	_wall(Vector3(cx - 4, 3.8, -17), Vector3(24, 7.6, 1.8), mat_stone)
	_wall(Vector3(cx + 8, 2.2, -17), Vector3(8, 4.4, 1.8), mat_dark)
	_wall(Vector3(cx - 2, 4.2, 17), Vector3(26, 8.4, 1.8), mat_stone)
	_wall(Vector3(cx - 13, 0.7, 0), Vector3(3.5, 1.4, 7.0), mat_obsidian)
