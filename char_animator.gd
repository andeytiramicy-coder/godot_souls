extends Node3D

var t: float = 0.0


func _process(delta: float) -> void:
	t += delta
	_animate_char("../Player", false, delta)
	_animate_char("../Boss", true, delta)


func _animate_char(path: String, is_boss: bool, delta: float) -> void:
	var body := get_node_or_null(path) as CharacterBody3D
	if not body:
		return
	var vis := body.get_node_or_null("Visual") as Node3D
	if not vis:
		return
	var rig := vis.get_node_or_null("HumanRig") as Node3D
	if not rig:
		return

	var leg_l := rig.get_node_or_null("LegL") as Node3D
	var leg_r := rig.get_node_or_null("LegR") as Node3D
	var arm_l := rig.get_node_or_null("ArmL") as Node3D
	var arm_r := rig.get_node_or_null("ArmR") as Node3D
	var cape := rig.get_node_or_null("CapePivot") as Node3D
	var head := rig.get_node_or_null("HeadPivot") as Node3D

	var horiz_speed := Vector2(body.velocity.x, body.velocity.z).length()
	var is_dodging: bool = bool(body.get("is_dodging")) if not is_boss else false
	var is_attacking: bool = bool(body.get("is_attacking")) if not is_boss else bool(body.get("is_busy"))
	var is_blocking: bool = bool(body.get("is_blocking")) if not is_boss else false

	# Кувырок вперед при перекате: группируем конечности и крутим риг
	if is_dodging:
		rig.position.y = lerp(rig.position.y, -0.35, 18.0 * delta)
		if leg_l: leg_l.rotation.x = lerp(leg_l.rotation.x, 1.3, 18.0 * delta)
		if leg_r: leg_r.rotation.x = lerp(leg_r.rotation.x, 1.3, 18.0 * delta)
		if arm_l: arm_l.rotation.x = lerp(arm_l.rotation.x, 1.4, 18.0 * delta)
		if arm_r: arm_r.rotation.x = lerp(arm_r.rotation.x, 1.4, 18.0 * delta)
		if cape: cape.rotation.x = lerp(cape.rotation.x, 1.1, 15.0 * delta)
		return

	rig.position.y = lerp(rig.position.y, abs(sin(t * 9.0)) * 0.05 if horiz_speed > 0.4 else 0.0, 12.0 * delta)

	# Походка и бег: ноги и руки в противофазе
	var freq := 7.0 if is_boss else 10.5
	var amp: float = clampf(horiz_speed / 6.0, 0.0, 1.0) * 0.78
	var swing := sin(t * freq) * amp

	if leg_l: leg_l.rotation.x = lerp(leg_l.rotation.x, swing, 14.0 * delta)
	if leg_r: leg_r.rotation.x = lerp(leg_r.rotation.x, -swing, 14.0 * delta)

	# Левая рука (блок щитом или мах при ходьбе)
	if arm_l:
		var target_l: float = 1.15 if is_blocking else -swing * 0.7
		arm_l.rotation.x = lerp(arm_l.rotation.x, target_l, 14.0 * delta)

	# Правая рука с мечом (замах при ударе или мах при ходьбе)
	if arm_r:
		var target_r: float = 1.45 if is_attacking else swing * 0.7
		arm_r.rotation.x = lerp(arm_r.rotation.x, target_r, 16.0 * delta)

	# Развевающийся плащ и легкое дыхание головы
	if cape:
		var cape_ang: float = 0.25 + amp * 0.65 + sin(t * 5.0) * 0.08
		cape.rotation.x = lerp(cape.rotation.x, cape_ang, 10.0 * delta)
	if head:
		head.rotation.x = sin(t * 2.5) * 0.04
