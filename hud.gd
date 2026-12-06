extends CanvasLayer

var hp_bar: ProgressBar
var stam_bar: ProgressBar
var estus_label: Label
var boss_panel: Control
var boss_bar: ProgressBar
var banner_panel: ColorRect
var banner_label: Label
var is_ended: bool = false


func _ready() -> void:
	_build_ui()
	await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.stats_changed.connect(_on_player_stats)
		player.died.connect(func(): _show_banner("YOU DIED", Color(0.65, 0.06, 0.06)))
	var boss := get_tree().get_first_node_in_group("boss")
	if boss:
		boss.hp_changed.connect(_on_boss_hp)
		boss.boss_died.connect(func(): _show_banner("HEIR OF FIRE DESTROYED", Color(0.85, 0.65, 0.15)))


func _build_ui() -> void:
	var top_box := VBoxContainer.new()
	top_box.position = Vector2(28, 24)
	add_child(top_box)

	hp_bar = _make_bar(Vector2(280, 18), Color(0.62, 0.08, 0.08))
	top_box.add_child(hp_bar)

	stam_bar = _make_bar(Vector2(230, 14), Color(0.14, 0.52, 0.22))
	top_box.add_child(stam_bar)

	estus_label = Label.new()
	estus_label.text = "ESTUS FLASK [R]: 3"
	estus_label.add_theme_color_override("font_color", Color(0.95, 0.72, 0.2))
	top_box.add_child(estus_label)

	boss_panel = VBoxContainer.new()
	boss_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	boss_panel.offset_left = 140
	boss_panel.offset_right = -140
	boss_panel.offset_top = -78
	boss_panel.offset_bottom = -28
	add_child(boss_panel)

	var boss_title := Label.new()
	boss_title.text = "LORD OF CINDER"
	boss_title.add_theme_color_override("font_color", Color(0.9, 0.85, 0.78))
	boss_panel.add_child(boss_title)

	boss_bar = _make_bar(Vector2(600, 16), Color(0.58, 0.06, 0.06))
	boss_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boss_panel.add_child(boss_bar)

	banner_panel = ColorRect.new()
	banner_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner_panel.color = Color(0.0, 0.0, 0.0, 0.78)
	banner_panel.visible = false
	add_child(banner_panel)

	banner_label = Label.new()
	banner_label.set_anchors_preset(Control.PRESET_CENTER)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.add_theme_font_size_override("font_size", 42)
	banner_panel.add_child(banner_label)


func _make_bar(sz: Vector2, fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = sz
	bar.show_percentage = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill_color
	bar.add_theme_stylebox_override("fill", sb)
	return bar


func _on_player_stats(hp: float, max_hp: float, stam: float, max_stam: float, estus: int) -> void:
	hp_bar.max_value = max_hp
	hp_bar.value = hp
	stam_bar.max_value = max_stam
	stam_bar.value = stam
	estus_label.text = "ESTUS FLASK [R]: %d" % estus


func _on_boss_hp(hp: float, max_hp: float, phase: int) -> void:
	boss_bar.max_value = max_hp
	boss_bar.value = hp
	if hp <= 0.0:
		boss_panel.visible = false


func _show_banner(title: String, col: Color) -> void:
	is_ended = true
	banner_panel.visible = true
	banner_label.add_theme_color_override("font_color", col)
	banner_label.text = "%s\n\n[Press SPACE or F5 to Rekindle]" % title


func _unhandled_input(event: InputEvent) -> void:
	if is_ended and event.is_action_pressed("dodge"):
		get_tree().reload_current_scene()
