extends Node3D

var bonfire_light: OmniLight3D
var t: float = 0.0


func _ready() -> void:
	await get_tree().process_frame
	_setup_cinematic_env()
	_spawn_ash_particles()
	bonfire_light = get_node_or_null("../BonfireLight") as OmniLight3D


func _setup_cinematic_env() -> void:
	var we := get_node_or_null("../WorldEnvironment") as WorldEnvironment
	if not we or not we.environment:
		return
	var env := we.environment
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_radius = 1.8
	env.ssao_intensity = 2.2
	env.ssil_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.95
	env.glow_bloom = 0.25
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.08


func _spawn_ash_particles() -> void:
	var p := GPUParticles3D.new()
	p.amount = 220
	p.lifetime = 6.5
	p.preprocess = 3.0
	p.visibility_aabb = AABB(Vector3(-25, 0, -25), Vector3(50, 18, 50))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(22.0, 8.0, 22.0)
	pm.direction = Vector3(0.3, -0.25, 0.2)
	pm.spread = 35.0
	pm.initial_velocity_min = 0.4
	pm.initial_velocity_max = 1.3
	pm.gravity = Vector3(0.15, -0.18, -0.1)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.8
	pm.turbulence_noise_scale = 2.5
	p.process_material = pm

	var mesh := SphereMesh.new()
	mesh.radius = 0.035
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.48, 0.12)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.42, 0.08)
	mat.emission_energy_multiplier = 3.8
	mesh.material = mat
	p.draw_pass_1 = mesh

	p.position = Vector3(0.0, 6.0, 0.0)
	add_child(p)


func _process(delta: float) -> void:
	t += delta
	if bonfire_light:
		var flicker := sin(t * 11.0) * 0.4 + cos(t * 19.3) * 0.25
		bonfire_light.light_energy = 4.2 + flicker
		bonfire_light.omni_range = 10.5 + flicker * 0.4
