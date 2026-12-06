extends Node3D


func _ready() -> void:
	await get_tree().process_frame
	_style_arena()
	_build_bonfire()
	_dress_player()
	_dress_boss()


func _mat(col: Color, metal: float = 0.2, rough: float = 0.7, emit: Color = Color.BLACK, emit_pwr: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	if emit_pwr > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_pwr
	return m


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _style_arena() -> void:
	var floor_mesh := get_node_or_null("../Floor/MeshInstance3D") as MeshInstance3D
	if floor_mesh: floor_mesh.material_override = _mat(Color(0.11, 0.1, 0.12), 0.1, 0.92)
	var col_mat := _mat(Color(0.18, 0.16, 0.17), 0.15, 0.85)
	var cap_mat := _mat(Color(0.25, 0.21, 0.18), 0.4, 0.6)
	for i in range(8):
		var ang := i * TAU / 8.0
		var pillar := Node3D.new()
		pillar.position = Vector3(cos(ang) * 18.0, 0.0, sin(ang) * 18.0)
		add_child(pillar)
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.75; cyl.bottom_radius = 0.9; cyl.height = 9.0
		_part(pillar, cyl, Vector3(0, 4.5, 0), col_mat)
		var box := BoxMesh.new()
		box.size = Vector3(2.2, 0.8, 2.2)
		_part(pillar, box, Vector3(0, 0.4, 0), cap_mat)
		_part(pillar, box, Vector3(0, 8.8, 0), cap_mat)


func _build_bonfire() -> void:
	var root := Node3D.new()
	add_child(root)
	var ash := CylinderMesh.new(); ash.top_radius = 0.9; ash.bottom_radius = 1.4; ash.height = 0.35
	_part(root, ash, Vector3(0, 0.15, 0), _mat(Color(0.12, 0.1, 0.1), 0.0, 0.95))
	var ember := SphereMesh.new(); ember.radius = 0.45
	_part(root, ember, Vector3(0, 0.25, 0), _mat(Color(1.0, 0.3, 0.05), 0.0, 0.8, Color(1.0, 0.35, 0.05), 3.5))
	var blade := BoxMesh.new(); blade.size = Vector3(0.08, 1.5, 0.16)
	_part(root, blade, Vector3(0, 0.85, 0), _mat(Color(0.6, 0.58, 0.55), 0.9, 0.3), Vector3(12, 20, -10))

	var p := GPUParticles3D.new()
	p.position = Vector3(0, 0.45, 0); p.amount = 32; p.lifetime = 1.1
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0); pm.spread = 22.0; pm.initial_velocity_min = 1.2; pm.initial_velocity_max = 2.4; pm.gravity = Vector3(0, 1.5, 0)
	p.process_material = pm
	var quad := SphereMesh.new(); quad.radius = 0.08
	quad.material = _mat(Color(1.0, 0.5, 0.1), 0.0, 0.5, Color(1.0, 0.45, 0.05), 4.0)
	p.draw_pass_1 = quad
	root.add_child(p)


func _dress_player() -> void:
	var vis := get_node_or_null("../Player/Visual") as Node3D
	if not vis: return
	var steel := _mat(Color(0.55, 0.58, 0.64), 0.88, 0.28)
	var body := vis.get_node_or_null("Mesh") as MeshInstance3D
	if body: body.material_override = steel

	var helm := CylinderMesh.new(); helm.top_radius = 0.34; helm.bottom_radius = 0.38; helm.height = 0.48
	_part(vis, helm, Vector3(0, 0.68, 0), steel)
	var visor := BoxMesh.new(); visor.size = Vector3(0.42, 0.08, 0.2)
	_part(vis, visor, Vector3(0, 0.7, -0.32), _mat(Color(0.05, 0.05, 0.06), 0.5, 0.4))
	var pauldron := SphereMesh.new(); pauldron.radius = 0.28
	_part(vis, pauldron, Vector3(-0.48, 0.35, 0), steel)
	_part(vis, pauldron, Vector3(0.48, 0.35, 0), steel)
	var cape := BoxMesh.new(); cape.size = Vector3(0.75, 1.15, 0.06)
	_part(vis, cape, Vector3(0, -0.05, 0.44), _mat(Color(0.48, 0.06, 0.08), 0.05, 0.85), Vector3(10, 0, 0))

	var shield := vis.get_node_or_null("ShieldMesh") as MeshInstance3D
	if shield:
		var sm := BoxMesh.new(); sm.size = Vector3(0.65, 0.95, 0.1)
		shield.mesh = sm; shield.material_override = steel
		var crest := BoxMesh.new(); crest.size = Vector3(0.25, 0.45, 0.12)
		_part(shield, crest, Vector3.ZERO, _mat(Color(0.85, 0.68, 0.22), 0.9, 0.25))

	var sword := vis.get_node_or_null("SwordPivot/SwordMesh") as MeshInstance3D
	if sword: sword.material_override = _mat(Color(0.82, 0.85, 0.9), 0.95, 0.18)


func _dress_boss() -> void:
	var vis := get_node_or_null("../Boss/Visual") as Node3D
	if not vis: return
	var dark_armor := _mat(Color(0.12, 0.11, 0.14), 0.85, 0.35)
	var fire_mat := _mat(Color(1.0, 0.3, 0.05), 0.2, 0.4, Color(1.0, 0.35, 0.05), 3.2)
	var body := vis.get_node_or_null("BodyMesh") as MeshInstance3D
	if body: body.material_override = dark_armor

	var crown := CylinderMesh.new(); crown.top_radius = 0.62; crown.bottom_radius = 0.52; crown.height = 0.5
	_part(vis, crown, Vector3(0, 1.15, 0), dark_armor)
	var eye := SphereMesh.new(); eye.radius = 0.08
	_part(vis, eye, Vector3(-0.22, 1.05, -0.58), fire_mat)
	_part(vis, eye, Vector3(0.22, 1.05, -0.58), fire_mat)
	var horn := CylinderMesh.new(); horn.top_radius = 0.0; horn.bottom_radius = 0.14; horn.height = 0.75
	_part(vis, horn, Vector3(-0.55, 1.45, 0), dark_armor, Vector3(0, 0, 28))
	_part(vis, horn, Vector3(0.55, 1.45, 0), dark_armor, Vector3(0, 0, -28))

	var bsword := vis.get_node_or_null("WeaponPivot/SwordMesh") as MeshInstance3D
	if bsword: bsword.material_override = fire_mat
