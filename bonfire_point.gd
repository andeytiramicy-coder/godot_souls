extends Area3D

@export var bonfire_title: String = "Костер Храма Огня"
var player_near: bool = false


func _ready() -> void:
	add_to_group("bonfire")
	_build_visual()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 3.2
	col.shape = sph
	add_child(col)

	var ash := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.7; cm.bottom_radius = 1.1; cm.height = 0.25
	var amat := StandardMaterial3D.new(); amat.albedo_color = Color(0.14, 0.12, 0.12)
	cm.material = amat; ash.mesh = cm; ash.position.y = 0.12
	add_child(ash)

	var ember := MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 0.35
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color(1.0, 0.35, 0.05)
	emat.emission_enabled = true; emat.emission = Color(1.0, 0.4, 0.08); emat.emission_energy_multiplier = 4.0
	sm.material = emat; ember.mesh = sm; ember.position.y = 0.22
	add_child(ember)

	var sword := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.07, 1.35, 0.14)
	var smat := StandardMaterial3D.new(); smat.albedo_color = Color(0.65, 0.62, 0.6); smat.metallic = 0.9
	bm.material = smat; sword.mesh = bm; sword.position.y = 0.75; sword.rotation_degrees = Vector3(14, 25, -8)
	add_child(sword)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.48, 0.14)
	light.light_energy = 3.5; light.omni_range = 9.0; light.position.y = 1.1
	add_child(light)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_near = true
		var hud := get_tree().get_first_node_in_group("rpg_hud")
		if hud and hud.has_method("set_prompt"):
			hud.set_prompt("[E] Отдохнуть у костра (%s)" % bonfire_title)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_near = false
		var hud := get_tree().get_first_node_in_group("rpg_hud")
		if hud and hud.has_method("set_prompt"):
			hud.set_prompt("")


func _unhandled_input(event: InputEvent) -> void:
	if player_near and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_rest_at_bonfire()


func _rest_at_bonfire() -> void:
	var gs := get_tree().get_first_node_in_group("game_state")
	if gs and gs.has_method("set_bonfire"):
		gs.set_bonfire(global_position, bonfire_title)

	var player := get_tree().get_first_node_in_group("player")
	if player:
		if gs:
			player.max_hp = gs.get_max_hp()
			player.max_stamina = gs.get_max_stamina()
		player.hp = player.max_hp
		player.stamina = player.max_stamina
		player.estus_charges = 3
		if player.has_method("_emit_stats"):
			player._emit_stats()

	var hud := get_tree().get_first_node_in_group("rpg_hud")
	if hud and hud.has_method("open_level_up"):
		hud.open_level_up(bonfire_title)
