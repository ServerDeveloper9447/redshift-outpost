extends Control

signal open_nasa_attribution_requested()
signal menu_requested()

var menu_btn: Button
var sol_pill_label: Label
var sol_dots_container: HBoxContainer
var live_badge_btn: Button
var power_bar: ProgressBar
var power_val_label: Label
var power_delta_label: Label
var oxygen_bar: ProgressBar
var oxygen_val_label: Label
var oxygen_delta_label: Label
var shield_bar: ProgressBar
var shield_val_label: Label
var shield_delta_label: Label
var science_val_label: Label
var science_delta_label: Label

var visual_frame: PanelContainer
var outpost_container_3d: Control
var gauges_grid: HBoxContainer

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()
	_connect_game_signals()

func _build_ui() -> void:
	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.add_theme_constant_override("separation", 8)
	add_child(main_vbox)

	var top_panel: PanelContainer = PanelContainer.new()
	top_panel.custom_minimum_size = Vector2(0, 48)
	var top_style: StyleBoxFlat = StyleBoxFlat.new()
	top_style.bg_color = Color("#12161f")
	top_style.border_color = Color("#262e3d")
	top_style.set_border_width_all(1)
	top_style.set_corner_radius_all(3)
	top_style.set_content_margin_all(8)
	top_panel.add_theme_stylebox_override("panel", top_style)
	main_vbox.add_child(top_panel)

	var top_hbox: HBoxContainer = HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 12)
	top_panel.add_child(top_hbox)

	var title_hbox: HBoxContainer = HBoxContainer.new()
	title_hbox.add_theme_constant_override("separation", 8)
	top_hbox.add_child(title_hbox)

	var icon_badge: Label = Label.new()
	icon_badge.text = "🔴"
	icon_badge.add_theme_font_size_override("font_size", 14)
	title_hbox.add_child(icon_badge)

	var title_vbox: VBoxContainer = VBoxContainer.new()
	var title_label: Label = Label.new()
	title_label.text = "REDSHIFT OUTPOST"
	var title_font: Font = load("res://assets/fonts/Resland.otf") as Font
	if title_font:
		title_label.add_theme_font_override("font", title_font)
	title_label.add_theme_font_size_override("font_size", 18)
	title_label.add_theme_color_override("font_color", Color("#e11d48"))
	var subtitle_label: Label = Label.new()
	subtitle_label.text = "NASA Mission Simulator"
	subtitle_label.add_theme_font_size_override("font_size", 10)
	subtitle_label.add_theme_color_override("font_color", Color("#8b949e"))
	title_vbox.add_child(title_label)
	title_vbox.add_child(subtitle_label)
	title_hbox.add_child(title_vbox)

	var left_spacer: Control = Control.new()
	left_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(left_spacer)

	var sol_panel: PanelContainer = PanelContainer.new()
	var sol_style: StyleBoxFlat = StyleBoxFlat.new()
	sol_style.bg_color = Color("#181d28")
	sol_style.border_color = Color("#d97706")
	sol_style.set_border_width_all(1)
	sol_style.set_corner_radius_all(3)
	sol_style.set_content_margin_all(6)
	sol_panel.add_theme_stylebox_override("panel", sol_style)
	top_hbox.add_child(sol_panel)

	var sol_vbox: VBoxContainer = VBoxContainer.new()
	sol_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	sol_vbox.add_theme_constant_override("separation", 3)
	sol_panel.add_child(sol_vbox)

	sol_pill_label = Label.new()
	sol_pill_label.text = "SOL 1 / 10"
	sol_pill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tech_font: Font = load("res://assets/fonts/tech_font.tres") as Font
	if tech_font:
		sol_pill_label.add_theme_font_override("font", tech_font)
	sol_pill_label.add_theme_font_size_override("font_size", 12)
	sol_pill_label.add_theme_color_override("font_color", Color("#f59e0b"))
	sol_vbox.add_child(sol_pill_label)

	sol_dots_container = HBoxContainer.new()
	sol_dots_container.alignment = BoxContainer.ALIGNMENT_CENTER
	sol_dots_container.add_theme_constant_override("separation", 4)
	sol_vbox.add_child(sol_dots_container)
	_update_sol_dots(1)

	var right_spacer: Control = Control.new()
	right_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(right_spacer)

	live_badge_btn = Button.new()
	live_badge_btn.custom_minimum_size = Vector2(180, 36)
	live_badge_btn.text = "🛰️ Curated NASA Archive"
	live_badge_btn.add_theme_font_size_override("font_size", 11)
	_style_nasa_btn(live_badge_btn, false)
	live_badge_btn.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		_on_nasa_badge_pressed()
	)
	top_hbox.add_child(live_badge_btn)

	menu_btn = Button.new()
	menu_btn.custom_minimum_size = Vector2(85, 36)
	menu_btn.text = "⚙️ Menu"
	menu_btn.add_theme_font_size_override("font_size", 11)
	_style_menu_btn(menu_btn)
	menu_btn.pressed.connect(func(): menu_requested.emit())
	top_hbox.add_child(menu_btn)

	visual_frame = PanelContainer.new()
	visual_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	visual_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	visual_frame.custom_minimum_size = Vector2(0, 220)
	var viewport_style: StyleBoxFlat = StyleBoxFlat.new()
	viewport_style.bg_color = Color("#0b0e14")
	viewport_style.border_color = Color("#262e3d")
	viewport_style.set_border_width_all(1)
	viewport_style.set_corner_radius_all(3)
	visual_frame.add_theme_stylebox_override("panel", viewport_style)
	main_vbox.add_child(visual_frame)

	var outpost_scene: PackedScene = load("res://scenes/Outpost3DContainer.tscn")
	if outpost_scene:
		outpost_container_3d = outpost_scene.instantiate()
		visual_frame.add_child(outpost_container_3d)

	var gauges_panel: PanelContainer = PanelContainer.new()
	gauges_panel.custom_minimum_size = Vector2(0, 72)
	var gauges_style: StyleBoxFlat = StyleBoxFlat.new()
	gauges_style.bg_color = Color("#12161f")
	gauges_style.border_color = Color("#262e3d")
	gauges_style.set_border_width_all(1)
	gauges_style.set_corner_radius_all(3)
	gauges_style.set_content_margin_all(8)
	gauges_panel.add_theme_stylebox_override("panel", gauges_style)
	main_vbox.add_child(gauges_panel)

	gauges_grid = HBoxContainer.new()
	gauges_grid.alignment = BoxContainer.ALIGNMENT_CENTER
	gauges_grid.add_theme_constant_override("separation", 8)
	gauges_panel.add_child(gauges_grid)

	var power_card: Control = _create_modern_meter("⚡ POWER", Color("#f59e0b"), "100%", "power")
	gauges_grid.add_child(power_card)

	var oxygen_card: Control = _create_modern_meter("🫁 OXYGEN", Color("#3b82f6"), "100%", "oxygen")
	gauges_grid.add_child(oxygen_card)

	var shield_card: Control = _create_modern_meter("🛡️ SHIELD", Color("#8b5cf6"), "100%", "shielding")
	gauges_grid.add_child(shield_card)

	var science_card: Control = _create_modern_science_meter()
	gauges_grid.add_child(science_card)

func _create_modern_meter(title: String, fill_color: Color, initial_val: String, resource_type: String) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#181d28")
	card_style.border_color = Color("#262e3d")
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(3)
	card_style.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", card_style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	var header_hbox: HBoxContainer = HBoxContainer.new()
	var title_label: Label = Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 10)
	title_label.add_theme_color_override("font_color", Color("#8b949e"))
	header_hbox.add_child(title_label)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(spacer)

	var delta_label: Label = Label.new()
	delta_label.text = ""
	var tech_font: Font = load("res://assets/fonts/tech_font.tres") as Font
	if tech_font:
		delta_label.add_theme_font_override("font", tech_font)
	delta_label.add_theme_font_size_override("font_size", 10)
	header_hbox.add_child(delta_label)

	var value_label: Label = Label.new()
	value_label.text = initial_val
	if tech_font:
		value_label.add_theme_font_override("font", tech_font)
	value_label.add_theme_font_size_override("font_size", 12)
	value_label.add_theme_color_override("font_color", fill_color)
	header_hbox.add_child(value_label)
	vbox.add_child(header_hbox)

	var progress_bar: ProgressBar = ProgressBar.new()
	progress_bar.min_value = 0.0
	progress_bar.max_value = 100.0
	progress_bar.value = 100.0
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size = Vector2(0, 7)

	var bar_background: StyleBoxFlat = StyleBoxFlat.new()
	bar_background.bg_color = Color("#0b0e14")
	bar_background.set_corner_radius_all(2)
	progress_bar.add_theme_stylebox_override("background", bar_background)

	var bar_fill: StyleBoxFlat = StyleBoxFlat.new()
	bar_fill.bg_color = fill_color
	bar_fill.set_corner_radius_all(2)
	progress_bar.add_theme_stylebox_override("fill", bar_fill)
	vbox.add_child(progress_bar)

	match resource_type:
		"power":
			power_bar = progress_bar
			power_val_label = value_label
			power_delta_label = delta_label
		"oxygen":
			oxygen_bar = progress_bar
			oxygen_val_label = value_label
			oxygen_delta_label = delta_label
		"shielding":
			shield_bar = progress_bar
			shield_val_label = value_label
			shield_delta_label = delta_label

	return card

func _create_modern_science_meter() -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#181d28")
	card_style.border_color = Color("#262e3d")
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(3)
	card_style.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", card_style)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	var header_hbox: HBoxContainer = HBoxContainer.new()
	var title_label: Label = Label.new()
	title_label.text = "🔬 SCIENCE"
	title_label.add_theme_font_size_override("font_size", 10)
	title_label.add_theme_color_override("font_color", Color("#8b949e"))
	header_hbox.add_child(title_label)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(spacer)

	science_delta_label = Label.new()
	science_delta_label.text = ""
	var tech_font: Font = load("res://assets/fonts/tech_font.tres") as Font
	if tech_font:
		science_delta_label.add_theme_font_override("font", tech_font)
	science_delta_label.add_theme_font_size_override("font_size", 10)
	header_hbox.add_child(science_delta_label)
	vbox.add_child(header_hbox)

	var science_hbox: HBoxContainer = HBoxContainer.new()
	science_hbox.alignment = BoxContainer.ALIGNMENT_CENTER

	science_val_label = Label.new()
	science_val_label.text = "0 PTS ⭐"
	if tech_font:
		science_val_label.add_theme_font_override("font", tech_font)
	science_val_label.add_theme_font_size_override("font_size", 13)
	science_val_label.add_theme_color_override("font_color", Color("#eab308"))
	science_hbox.add_child(science_val_label)
	vbox.add_child(science_hbox)

	return card

func _update_sol_dots(current_sol: int) -> void:
	# deleting and recreating 10 dots every turn is peak performance
	for child in sol_dots_container.get_children():
		child.queue_free()

	for sol_index in range(1, 11):
		var dot: ColorRect = ColorRect.new()
		dot.custom_minimum_size = Vector2(7, 7)
		if sol_index == current_sol:
			dot.color = Color("#f59e0b")
		elif sol_index < current_sol:
			dot.color = Color("#22c55e")
		else:
			dot.color = Color("#262e3d")
		sol_dots_container.add_child(dot)

func _style_nasa_btn(button: Button, is_live: bool) -> void:
	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.set_corner_radius_all(3)
	button_style.set_content_margin_all(6)
	if is_live:
		button_style.bg_color = Color("#12261a")
		button_style.border_color = Color("#22c55e")
		button_style.set_border_width_all(1)
		button.text = "🟢 LIVE NASA Feed"
	else:
		button_style.bg_color = Color("#181d28")
		button_style.border_color = Color("#333e52")
		button_style.set_border_width_all(1)
		button.text = "🛰️ Curated NASA Archive"
	button.add_theme_stylebox_override("normal", button_style)
	var hover_style: StyleBoxFlat = button_style.duplicate()
	hover_style.bg_color = Color("#202736")
	hover_style.border_color = Color("#60a5fa")
	button.add_theme_stylebox_override("hover", hover_style)

func _style_menu_btn(button: Button) -> void:
	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.set_corner_radius_all(3)
	button_style.set_content_margin_all(6)
	button_style.bg_color = Color("#181d28")
	button_style.border_color = Color("#333e52")
	button_style.set_border_width_all(1)
	button.add_theme_stylebox_override("normal", button_style)
	var hover_style: StyleBoxFlat = button_style.duplicate()
	hover_style.bg_color = Color("#202736")
	hover_style.border_color = Color("#60a5fa")
	button.add_theme_stylebox_override("hover", hover_style)
	button.add_theme_color_override("font_color", Color("#e6edf3"))

func _connect_game_signals() -> void:
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.resources_updated.connect(_on_resources_updated)
		game_state.sol_started.connect(_on_sol_started)
	var data_manager = get_node_or_null("/root/DataManager")
	if data_manager:
		data_manager.data_ready.connect(_on_data_ready)

func _on_data_ready(is_live: bool, _message: String) -> void:
	if live_badge_btn:
		_style_nasa_btn(live_badge_btn, is_live)

func _on_nasa_badge_pressed() -> void:
	open_nasa_attribution_requested.emit()

func _on_sol_started(sol_number: int, _sol_data: Dictionary) -> void:
	if sol_pill_label:
		sol_pill_label.text = "SOL " + str(sol_number) + " / 10"
		_update_sol_dots(sol_number)
		var tween: Tween = create_tween()
		tween.tween_property(sol_pill_label, "scale", Vector2(1.15, 1.15), 0.15)
		tween.tween_property(sol_pill_label, "scale", Vector2(1.0, 1.0), 0.15)

func _on_resources_updated(power: float, oxygen: float, shielding: float, science: int, deltas: Dictionary) -> void:
	_animate_bar(power_bar, power)
	_animate_bar(oxygen_bar, oxygen)
	_animate_bar(shield_bar, shielding)

	if power_val_label:
		power_val_label.text = str(int(power)) + "%"
		_color_val_label(power_val_label, power)
	if oxygen_val_label:
		oxygen_val_label.text = str(int(oxygen)) + "%"
		_color_val_label(oxygen_val_label, oxygen)
	if shield_val_label:
		shield_val_label.text = str(int(shielding)) + "%"
		_color_val_label(shield_val_label, shielding)
	if science_val_label:
		science_val_label.text = str(science) + " PTS ⭐"

	if deltas.has("power"):
		_display_delta(power_delta_label, float(deltas["power"]))
	if deltas.has("oxygen"):
		_display_delta(oxygen_delta_label, float(deltas["oxygen"]))
	if deltas.has("shielding"):
		_display_delta(shield_delta_label, float(deltas["shielding"]))
	if deltas.has("science"):
		_display_delta(science_delta_label, float(deltas["science"]))

func _animate_bar(bar: ProgressBar, target_value: float) -> void:
	if bar:
		var tween: Tween = create_tween()
		tween.tween_property(bar, "value", target_value, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _color_val_label(label: Label, value: float) -> void:
	if value <= 25.0:
		label.add_theme_color_override("font_color", Color("#ef4444"))
	elif value <= 50.0:
		label.add_theme_color_override("font_color", Color("#f59e0b"))
	else:
		label.add_theme_color_override("font_color", Color("#22c55e"))

func _display_delta(label: Label, delta_value: float) -> void:
	if label == null:
		return
	if delta_value > 0:
		label.text = "+" + str(int(delta_value))
		label.add_theme_color_override("font_color", Color("#4ade80"))
	elif delta_value < 0:
		label.text = str(int(delta_value))
		label.add_theme_color_override("font_color", Color("#f87171"))
	else:
		label.text = "0"
		label.add_theme_color_override("font_color", Color("#8b949e"))

	# fading out the delta number after a bit
	var tween: Tween = create_tween()
	label.modulate.a = 1.0
	tween.tween_interval(1.8)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
