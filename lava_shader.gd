extends Node3D

const LAVA_CODE := """
shader_type spatial;
render_mode cull_disabled;

uniform float speed : hint_range(0.1, 4.0) = 1.2;
uniform float scale : hint_range(1.0, 20.0) = 6.0;
uniform float glow_power : hint_range(1.0, 10.0) = 4.2;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	vec2 uv = UV * scale;
	float t = TIME * speed;
	float n1 = noise(uv + vec2(t * 0.4, -t * 0.9));
	float n2 = noise(uv * 2.1 - vec2(t * 0.6, t * 0.5));
	float cracks = smoothstep(0.38, 0.72, n1 * 0.6 + n2 * 0.4);
	vec3 dark_rock = vec3(0.08, 0.05, 0.05);
	vec3 lava_col = mix(vec3(0.95, 0.18, 0.02), vec3(1.0, 0.78, 0.15), cracks);
	ALBEDO = mix(dark_rock, lava_col, cracks);
	EMISSION = lava_col * cracks * glow_power;
	ROUGHNESS = mix(0.85, 0.25, cracks);
}
"""

const RUNE_CODE := """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ang = atan(p.y, p.x) + TIME * 0.45;
	float outer = smoothstep(0.03, 0.0, abs(r - 0.88));
	float inner = smoothstep(0.025, 0.0, abs(r - 0.64));
	float runes = step(0.35, sin(ang * 16.0)) * smoothstep(0.09, 0.0, abs(r - 0.76));
	float pulse = 0.75 + 0.25 * sin(TIME * 3.0);
	float alpha = clamp((outer + inner + runes) * pulse, 0.0, 1.0);
	ALBEDO = vec3(1.0, 0.42, 0.08);
	ALPHA = alpha * 0.85;
}
"""


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	_apply_lava_to_boss_sword()
	_apply_lava_to_bonfire()
	_create_rune_circle()


func _make_shader_mat(code: String, params: Dictionary = {}) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = code
	var mat := ShaderMaterial.new()
	mat.shader = sh
	for k in params:
		mat.set_shader_parameter(k, params[k])
	return mat


func _apply_lava_to_boss_sword() -> void:
	var boss := get_node_or_null("../Boss")
	if not boss:
		return
	var sword := boss.find_child("SwordMesh", true, false) as MeshInstance3D
	if sword:
		sword.material_override = _make_shader_mat(LAVA_CODE, {"speed": 1.6, "scale": 7.0, "glow_power": 5.0})


func _apply_lava_to_bonfire() -> void:
	var gfx := get_node_or_null("../GraphicsSetup")
	if not gfx:
		return
	for mi in gfx.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh is SphereMesh and mi.mesh.radius > 0.3:
			mi.material_override = _make_shader_mat(LAVA_CODE, {"speed": 0.9, "scale": 5.0, "glow_power": 4.5})


func _create_rune_circle() -> void:
	var ring := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(7.5, 7.5)
	ring.mesh = pm
	ring.position = Vector3(0.0, 0.03, 0.0)
	ring.material_override = _make_shader_mat(RUNE_CODE)
	add_child(ring)
