extends Node3D

var mob_bars: Array[Dictionary] = []


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_smooth_humanoid("../Player/Visual/HumanRig", false)
	for b in get_tree().get_nodes_in_group("boss"):
		if b.is_in_group("mob"):
			_smooth_mob(b)
		else:
			var rig := b.get_node_or_null("Visual/HumanRig")
			if rig:
				_smooth_humanoid_node(rig, true)


func _smooth_humanoid(rig_path: String, is_boss: bool) -> void:
	var rig := get_node_or_null(rig_path) as Node3D
	if rig:
		_smooth_humanoid_node(rig, is_boss)


func _smooth_humanoid_node(rig: Node3D, is_boss: bool) -> void:
	for mi in rig.find_children("*", "MeshInstance3D", true, false):
		if not (mi.mesh is BoxMesh):
			continue
		var sz: Vector3 = mi.mesh.size
		var p_name: String = str(mi.get_parent().name) if mi.get_parent() else ""

		if p_name == "CapePivot":
			var cm := CylinderMesh.new()
			cm.top_radius = sz.x * 0.42
			cm.bottom_radius = sz.x * 0.72
			cm.height = sz.y
			cm.radial_segments = 12
			mi.mesh = cm
			mi.scale = Vector3(1.0, 1.0, 0.25)
		elif p_name == "HeadPivot" and sz.y > 0.2:
			var hm := SphereMesh.new()
			hm.radius = sz.x * 0.56
			hm.height = sz.y * 1.15
			mi.mesh = hm
		elif sz.y > 0.45:
			var cap := CapsuleMesh.new()
			cap.radius = max(sz.x, sz.z) * 0.48
			cap.height = sz.y * 1.05
			mi.mesh = cap
		elif sz.x > 0.18 and sz.y > 0.18 and abs(sz.x - sz.y) < 0.08:
			var sph := SphereMesh.new()
			sph.radius = sz.x * 0.62
			sph.height = sz.y * 1.1
			mi.mesh = sph

	_polish_sword(rig.get_parent(), is_boss)


func _polish_sword(vis: Node, is_boss: bool) -> void:
	if not vis:
		return
	var sword := vis.find_child("SwordMesh", true, false) as MeshInstance3D
	if not sword:
		return
	var prism := PrismMesh.new()
	prism.size = Vector3(0.22 if is_boss else 0.12, 2.3 if is_boss else 1.4, 0.05)
	sword.mesh = prism
	sword.rotation_degrees = Vector3(90, 0, 0)


func _smooth_mob(mob: Node3D) -> void:
	var vis := mob.get_node_or_null("Visual")
	if vis:
		for mi in vis.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh is BoxMesh:
				var sz: Vector3 = mi.mesh.size
				if sz.z > 0.9:
					var pm := PrismMesh.new()
					pm.size = Vector3(0.11, sz.z, 0.04)
					mi.mesh = pm
					mi.rotation_degrees = Vector3(90, 0, 0)
				elif sz.y > 0.4:
					var cap := CapsuleMesh.new()
					cap.radius = sz.x * 0.48
					cap.height = sz.y * 1.05
					mi.mesh = cap
				else:
					var sph := SphereMesh.new()
					sph.radius = sz.x * 0.55
					mi.mesh = sph

	var bar_root := Node3D.new()
	bar_root.position = Vector3(0, 2.25, 0)
	mob.add_child(bar_root)

	var bg := MeshInstance3D.new()
	var bg_m := QuadMesh.new()
	bg_m.size = Vector2(1.05, 0.13)
	var bg_mat := StandardMaterial3D.new()
	bg_mat.albedo_color = Color(0.06, 0.05, 0.05, 0.85)
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bg_m.material = bg_mat
	bg.mesh = bg_m
	bar_root.add_child(bg)

	var fg := MeshInstance3D.new()
	var fg_m := QuadMesh.new()
	fg_m.size = Vector2(0.98, 0.08)
	var fg_mat := StandardMaterial3D.new()
	fg_mat.albedo_color = Color(0.85, 0.14, 0.1)
	fg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fg_m.material = fg_mat
	fg.mesh = fg_m
	fg.position.z = 0.01
	bar_root.add_child(fg)

	mob_bars.append({"mob": mob, "fg": fg, "root": bar_root})


func _process(_delta: float) -> void:
	for i in range(mob_bars.size() - 1, -1, -1):
		var item: Dictionary = mob_bars[i]
		var mob: Node3D = item["mob"]
		if not is_instance_valid(mob) or mob.get("hp") <= 0.0:
			mob_bars.remove_at(i)
			continue
		var ratio: float = clampf(float(mob.get("hp")) / max(1.0, float(mob.get("max_hp"))), 0.0, 1.0)
		var fg: MeshInstance3D = item["fg"]
		fg.scale.x = ratio
		item["root"].visible = ratio < 0.99
