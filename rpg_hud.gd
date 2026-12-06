extends CanvasLayer

var souls_label: Label
var prompt_label: Label
var zone_label: Label
var level_panel: PanelContainer
var info_label: Label
var gs: Node


func _ready() -> void:
	add_to_group("rpg_hud")
	_build_ui()
	await get_tree().process_frame
	gs = get_tree().get_first_node_in_group("game_state")
	if gs:
		gs.souls_changed.connect(func(s): souls_label.text = "ДУШИ: %d" % s)
		gs.zone_entered.connect(_show_zone_banner)
		souls_label.text = "ДУШИ: %d" % gs.souls


func _build_ui() -> void:
	souls_label = Label.new()
	souls_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	souls_label.offset_left = -220; souls_label.offset_top = -54
	souls_label.offset_right = -24; souls_label.offset_bottom = -20
	souls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	souls_label.add_theme_font_size_override("font_size", 22)
	souls_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.72))
	add_child(souls_label)

	prompt_label = Label.new()
	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.offset_left = -260; prompt_label.offset_top = -135
	prompt_label.offset_right = 260; prompt_label.offset_bottom = -100
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	add_child(prompt_label)

	zone_label = Label.new()
	zone_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	zone_label.offset_left = -350; zone_label.offset_top = 95
	zone_label.offset_right = 350; zone_label.offset_bottom = 155
	zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zone_label.add_theme_font_size_override("font_size", 36)
	zone_label.add_theme_color_override("font_color", Color(0.92, 0.82, 0.62))
	zone_label.modulate.a = 0.0
	add_child(zone_label)

	level_panel = PanelContainer.new()
	level_panel.set_anchors_preset(Control.PRESET_CENTER)
	level_panel.offset_left = -210; level_panel.offset_top = -150
	level_panel.offset_right = 210; level_panel.offset_bottom = 150
	level_panel.visible = false
	add_child(level_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	level_panel.add_child(vbox)

	info_label = Label.new()
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(info_label)

	for st in [["vigor", "+ Здоровье (Vigor)"], ["endurance", "+ Выносливость (Endurance)"], ["strength", "+ Сила меча (Strength)"]]:
		var btn := Button.new()
		btn.text = st[1]
		btn.pressed.connect(func(): _on_upgrade(st[0]))
		vbox.add_child(btn)

	var close_btn := Button.new()
	close_btn.text = "Встать от костра [Esc]"
	close_btn.pressed.connect(_close_level_up)
	vbox.add_child(close_btn)


func set_prompt(txt: String) -> void:
	prompt_label.text = txt


func _show_zone_banner(title: String) -> void:
	zone_label.text = title
	var tw := create_tween()
	tw.tween_property(zone_label, "modulate:a", 1.0, 0.5)
	tw.tween_interval(2.0)
	tw.tween_property(zone_label, "modulate:a", 0.0, 0.8)


func open_level_up(bonfire_name: String) -> void:
	level_panel.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_stats_text(bonfire_name)


func _refresh_stats_text(title: String = "Костер") -> void:
	if not gs: return
	info_label.text = "%s\nДуши: %d | Цена уровня: %d\nVigor: %d  |  Endurance: %d  |  Strength: %d" % [
		title, gs.souls, gs.get_upgrade_cost(), gs.vigor, gs.endurance, gs.strength
	]


func _on_upgrade(stat_name: String) -> void:
	if gs and gs.upgrade_stat(stat_name):
		var p := get_tree().get_first_node_in_group("player")
		if p:
			p.max_hp = gs.get_max_hp(); p.hp = p.max_hp
			p.max_stamina = gs.get_max_stamina(); p.stamina = p.max_stamina
			if p.has_method("_emit_stats"): p._emit_stats()
		_refresh_stats_text()


func _close_level_up() -> void:
	level_panel.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
