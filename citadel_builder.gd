extends Node3D


func build_east_and_roads(parent: Node3D, mat_dark: Material, mat_obsidian: Material, mat_gold: Material, mat_fire: Material) -> void:
	var cx := 74.0
	_wall(parent, Vector3(cx, 0.2, 0), Vector3(36, 0.4, 38), mat_obsidian)
	_wall(parent, Vector3(cx + 12, 0.6, 0), Vector3(10, 0.8, 18), mat_dark)
	_wall(parent, Vector3(cx + 15, 2.8, 0), Vector3(2.2, 4.5, 4.2), mat_obsidian)
	_wall(parent, Vector3(cx + 14.2, 1.4, 0), Vector3(2.0, 1.2, 2.4), mat_gold)
	_wall(parent, Vector3(cx + 18, 7.5, 0), Vector3(2.5, 15.0, 38), mat_obsidian)
	_wall(parent, Vector3(cx, 6.0, -19), Vector3(36, 12.0, 2.2), mat_obsidian)
	_wall(parent, Vector3(cx, 6.0, 19), Vector3(36, 12.0, 2.2), mat_obsidian)

	for pos in [Vector3(cx + 18, 0, -19), Vector3(cx + 18, 0, 19), Vector3(cx - 16, 0, -19), Vector3(cx - 16, 0, 19)]:
		var h := 17.0 if pos.x > cx else 13.0
		_wall(parent, pos + Vector3(0, h * 0.5, 0), Vector3(4.5, h, 4.5), mat_obsidian)
		_wall(parent, pos + Vector3(0, h + 0.3, 0), Vector3(5.2, 0.6, 5.2), mat_dark)

	for d in [18.0, 32.0, 46.0]:
		for bpos in [Vector3(-4.2, 0, -d), Vector3(4.2, 0, -d), Vector3(-d, 0, -4.2), Vector3(-d, 0, 4.2), Vector3(d, 0, -4.2), Vector3(d, 0, 4.2)]:
			_brazier(parent, bpos, mat_dark, mat_gold, mat_fire)


func _wall(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	parent.add_child(sb)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	bm.material = mat
	mi.mesh = bm
	sb.add_child(mi)


func _brazier(parent: Node3D, pos: Vector3, mat_dark: Material, mat_gold: Material, mat_fire: Material) -> void:
	_wall(parent, pos + Vector3(0, 0.45, 0), Vector3(0.9, 0.9, 0.9), mat_dark)
	_wall(parent, pos + Vector3(0, 1.0, 0), Vector3(1.15, 0.25, 1.15), mat_gold)
	var fire := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.38
	sm.material = mat_fire
	fire.mesh = sm
	fire.position = pos + Vector3(0, 1.25, 0)
	parent.add_child(fire)
