extends Node3D


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_build_humanoid("../Player/Visual", false)
	_build_humanoid("../Boss/Visual", true)


func _mat(col: Color, metal: float = 0.85, rough: float = 0.3, emit: Color = Color.BLACK, emit_pwr: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	if emit_pwr > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_pwr
	return m


func _box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _pivot(parent: Node3D, node_name: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = pos
	parent.add_child(n)
	return n


func _build_humanoid(vis_path: String, is_boss: bool) -> void:
	var vis := get_node_or_null(vis_path) as Node3D
	if not vis: return

	for child in vis.get_children():
		if child is MeshInstance3D and child.name != "ShieldMesh":
			child.visible = false

	var s := 1.48 if is_boss else 1.0
	var armor := _mat(Color(0.13, 0.12, 0.16) if is_boss else Color(0.56, 0.6, 0.68), 0.88, 0.28)
	var trim := _mat(Color(1.0, 0.28, 0.05) if is_boss else Color(0.85, 0.68, 0.22), 0.9, 0.25, Color(1.0, 0.3, 0.05) if is_boss else Color.BLACK, 2.2 if is_boss else 0.0)
	var cloth := _mat(Color(0.18, 0.04, 0.05) if is_boss else Color(0.52, 0.06, 0.08), 0.05, 0.88)

	var rig := _pivot(vis, "HumanRig", Vector3.ZERO)

	# Торс и пояс
	_box(rig, Vector3(0.56, 0.66, 0.32) * s, Vector3(0, 0.18, 0) * s, armor)
	_box(rig, Vector3(0.46, 0.16, 0.34) * s, Vector3(0, -0.16, 0) * s, trim)

	# Голова и шлем
	var head := _pivot(rig, "HeadPivot", Vector3(0, 0.56, 0) * s)
	_box(head, Vector3(0.32, 0.34, 0.34) * s, Vector3(0, 0.18, 0) * s, armor)
	_box(head, Vector3(0.28, 0.06, 0.06) * s, Vector3(0, 0.2, -0.17) * s, trim if is_boss else _mat(Color(0.05, 0.05, 0.06), 0.4, 0.5))

	if is_boss:
		_box(head, Vector3(0.08, 0.34, 0.08) * s, Vector3(-0.2, 0.42, 0) * s, armor, Vector3(0, 0, 22))
		_box(head, Vector3(0.08, 0.34, 0.08) * s, Vector3(0.2, 0.42, 0) * s, armor, Vector3(0, 0, -22))

	# Плащ за спиной
	var cape := _pivot(rig, "CapePivot", Vector3(0, 0.46, 0.18) * s)
	_box(cape, Vector3(0.56, 0.96, 0.04) * s, Vector3(0, -0.48, 0.04) * s, cloth, Vector3(8, 0, 0))

	# Ноги (левая и правая)
	for side in [-1.0, 1.0]:
		var leg_name := "LegL" if side < 0 else "LegR"
		var leg := _pivot(rig, leg_name, Vector3(0.16 * side, -0.22, 0) * s)
		_box(leg, Vector3(0.19, 0.62, 0.21) * s, Vector3(0, -0.31, 0) * s, armor)
		_box(leg, Vector3(0.2, 0.12, 0.28) * s, Vector3(0, -0.62, -0.04) * s, trim)

	# Руки (левая и правая)
	for side in [-1.0, 1.0]:
		var arm_name := "ArmL" if side < 0 else "ArmR"
		var arm := _pivot(rig, arm_name, Vector3(0.38 * side, 0.44, 0) * s)
		_box(arm, Vector3(0.22, 0.22, 0.24) * s, Vector3(0.03 * side, 0.02, 0) * s, trim)
		_box(arm, Vector3(0.16, 0.56, 0.16) * s, Vector3(0.02 * side, -0.28, 0) * s, armor)

	var weapon := vis.get_node_or_null("SwordPivot") if not is_boss else vis.get_node_or_null("WeaponPivot")
	var arm_r := rig.get_node_or_null("ArmR")
	if weapon and arm_r:
		weapon.reparent(arm_r)
		weapon.position = Vector3(0.0, -0.48, -0.05) * s

	var shield := vis.get_node_or_null("ShieldMesh")
	var arm_l := rig.get_node_or_null("ArmL")
	if shield and arm_l:
		shield.reparent(arm_l)
		shield.position = Vector3(-0.1, -0.32, -0.18) * s
