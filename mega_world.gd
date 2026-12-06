extends Node3D

var bonfire_script := preload("res://bonfire_point.gd")
var mat_stone: StandardMaterial3D
var mat_dark: StandardMaterial3D
var player: Node3D


func _ready() -> void:
	await get_tree().process_frame
	_init_materials()
	_clear_base_floor()
	_build_firelink_hub()
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = Vector3(0.0, 1.2, 6.0)


func _init_materials() -> void:
	mat_stone = StandardMaterial3D.new()
	mat_stone.albedo_color = Color(0.26, 0.24, 0.23)
	mat_stone.metallic = 0.08
	mat_stone.roughness = 0.88

	mat_dark = StandardMaterial3D.new()
	mat_dark.albedo_color = Color(0.14, 0.13, 0.15)
	mat_dark.metallic = 0.2
	mat_dark.roughness = 0.85


func _box(pos: Vector3, sz: Vector3, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	add_child(sb)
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


func _clear_base_floor() -> void:
	var fl := get_node_or_null("../Floor")
	if fl:
		fl.queue_free()


func _build_firelink_hub() -> void:
	_box(Vector3(0, -1.5, 0), Vector3(32, 3.0, 32), mat_stone)
	for i in range(12):
		var a := i * TAU / 12.0
		if abs(cos(a)) > 0.92 or abs(sin(a)) > 0.92:
			continue
		_box(Vector3(cos(a) * 14.0, 4.0, sin(a) * 14.0), Vector3(1.2, 8.0, 1.2), mat_dark)

	var bf := Area3D.new()
	bf.set_script(bonfire_script)
	bf.bonfire_title = "Храм Огня"
	bf.position = Vector3(0, 0, 0)
	add_child(bf)


func _process(_delta: float) -> void:
	if not player or not is_instance_valid(player):
		return
	var gs := get_tree().get_first_node_in_group("game_state")
	if gs and player.global_position.length() <= 16.0:
		gs.enter_zone("ХРАМ ОГНЯ")
	if player.global_position.y < -18.0:
		player.global_position = gs.last_bonfire_pos if gs else Vector3(0, 1.2, 6)
		if player.has_method("take_damage"):
			player.take_damage(999.0, player.global_position)
