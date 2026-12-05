extends Control

signal start_game_requested
signal resume_game_requested
signal restart_game_requested
signal quit_game_requested
signal exit_to_menu_requested
signal settings_opened
signal settings_closed

var is_in_game: bool = false

var bg_texture_rect: TextureRect
var bg_vignette: ColorRect
var top_telemetry_bar: MarginContainer
var bottom_credit_bar: MarginContainer
var overlay_bg: ColorRect
var center_container: CenterContainer
var menu_card: PanelContainer
var settings_card: PanelContainer
var telemetry_chips_hbox: HBoxContainer

var master_slider: HSlider
var master_mute_btn: Button
var master_val_label: Label

var ambient_slider: HSlider
var ambient_mute_btn: Button
var ambient_val_label: Label

var sfx_slider: HSlider
var sfx_mute_btn: Button
var sfx_val_label: Label

var title_label: Label
var subtitle_label: Label
var status_pill_label: Label
var start_btn: Button
var restart_btn: Button
var settings_btn: Button
var quit_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_sync_audio_settings()
	show_main_menu(false)

func _build_ui() -> void:
	bg_texture_rect = TextureRect.new()
	bg_texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var background_texture: Texture2D = load("res://assets/textures/menu_background.png") as Texture2D
	if background_texture:
		bg_texture_rect.texture = background_texture
	add_child(bg_texture_rect)

	bg_vignette = ColorRect.new()
	bg_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_vignette.color = Color(0.03, 0.04, 0.06, 0.45)
	add_child(bg_vignette)

	overlay_bg = ColorRect.new()
	overlay_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_bg.color = Color(0.03, 0.04, 0.06, 0.88)
	add_child(overlay_bg)

	_build_top_telemetry_bar()

	center_container = CenterContainer.new()
	center_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center_container)

	_build_menu_card()
	_build_settings_card()
	_build_bottom_credit_bar()

func _build_top_telemetry_bar() -> void:
	top_telemetry_bar = MarginContainer.new()
	top_telemetry_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_telemetry_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_telemetry_bar.add_theme_constant_override("margin_left", 28)
	top_telemetry_bar.add_theme_constant_override("margin_top", 18)
	top_telemetry_bar.add_theme_constant_override("margin_right", 28)
	add_child(top_telemetry_bar)

	var hbox: HBoxContainer = HBoxContainer.new()
	top_telemetry_bar.add_child(hbox)

	var left_panel: PanelContainer = PanelContainer.new()
	var left_panel_style: StyleBoxFlat = StyleBoxFlat.new()
	left_panel_style.bg_color = Color(0.07, 0.09, 0.12, 0.88)
	left_panel_style.border_color = Color("#262e3d")
	left_panel_style.set_border_width_all(1)
	left_panel_style.set_corner_radius_all(3)
	left_panel_style.set_content_margin_all(6)
	left_panel.add_theme_stylebox_override("panel", left_panel_style)
	var left_label: Label = Label.new()
	left_label.text = "🔴 NASA SPACE APPS • AMES RESEARCH CENTER"
	left_label.add_theme_font_size_override("font_size", 11)
	left_label.add_theme_color_override("font_color", Color("#e6edf3"))
	left_panel.add_child(left_label)
	hbox.add_child(left_panel)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	var right_panel: PanelContainer = PanelContainer.new()
	var right_panel_style: StyleBoxFlat = left_panel_style.duplicate()
	right_panel.add_theme_stylebox_override("panel", right_panel_style)
	var right_label: Label = Label.new()
	right_label.text = "CHRYSE PLANITIA SECTOR-4 • LAT 22.8°N LON 49.9°W • HAB-01"
	var tech_font: Font = load("res://assets/fonts/tech_font.tres") as Font
	if tech_font:
		right_label.add_theme_font_override("font", tech_font)
	right_label.add_theme_font_size_override("font_size", 11)
	right_label.add_theme_color_override("font_color", Color("#60a5fa"))
	right_panel.add_child(right_label)
	hbox.add_child(right_panel)

func _build_bottom_credit_bar() -> void:
	bottom_credit_bar = MarginContainer.new()
	bottom_credit_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_credit_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_credit_bar.add_theme_constant_override("margin_left", 28)
	bottom_credit_bar.add_theme_constant_override("margin_bottom", 16)
	bottom_credit_bar.add_theme_constant_override("margin_right", 28)
	add_child(bottom_credit_bar)

	var hbox: HBoxContainer = HBoxContainer.new()
	bottom_credit_bar.add_child(hbox)

	var left_label: Label = Label.new()
	left_label.text = "🛰️ MARS RECONNAISSANCE ORBITER RELAY: 100% TELEMETRY SYNC"
	left_label.add_theme_font_size_override("font_size", 11)
	left_label.add_theme_color_override("font_color", Color("#8b949e"))
	hbox.add_child(left_label)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	var right_label: Label = Label.new()
	right_label.text = "GODOT 4.7 • VULKAN MOBILE RENDERER"
	right_label.add_theme_font_size_override("font_size", 11)
	right_label.add_theme_color_override("font_color", Color("#6e7681"))
	hbox.add_child(right_label)

func _build_menu_card() -> void:
	menu_card = PanelContainer.new()
	menu_card.custom_minimum_size = Vector2(460, 520)

	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color(0.071, 0.086, 0.122, 0.94)
	card_style.border_color = Color("#333e52")
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(4)
	card_style.set_content_margin_all(28)
	card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.7)
	card_style.shadow_size = 20
	menu_card.add_theme_stylebox_override("panel", card_style)
	center_container.add_child(menu_card)

	var card_vbox: VBoxContainer = VBoxContainer.new()
	card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	card_vbox.add_theme_constant_override("separation", 14)
	menu_card.add_child(card_vbox)

	var badge_label: Label = Label.new()
	badge_label.text = "🔴  🚀  🛰️"
	badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_label.add_theme_font_size_override("font_size", 22)
	card_vbox.add_child(badge_label)

	var title_vbox: VBoxContainer = VBoxContainer.new()
	title_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	title_vbox.add_theme_constant_override("separation", 4)
	card_vbox.add_child(title_vbox)

	title_label = Label.new()
	title_label.text = "REDSHIFT OUTPOST"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title_font: Font = load("res://assets/fonts/Resland.otf") as Font
	if title_font:
		title_label.add_theme_font_override("font", title_font)
	title_label.add_theme_font_size_override("font_size", 34)
	title_label.add_theme_color_override("font_color", Color("#e11d48"))
	title_vbox.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.text = "NASA SPACE APPS CHALLENGE • 2026"
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.add_theme_font_size_override("font_size", 11)
	subtitle_label.add_theme_color_override("font_color", Color("#60a5fa"))
	title_vbox.add_child(subtitle_label)

	var tag_label: Label = Label.new()
	tag_label.text = "Junior Astronaut Martian Mission Simulator\nChryse Planitia Research Station HAB-01"
	tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_label.add_theme_font_size_override("font_size", 11)
	tag_label.add_theme_color_override("font_color", Color("#8b949e"))
	title_vbox.add_child(tag_label)

	var status_panel: PanelContainer = PanelContainer.new()
	var status_style: StyleBoxFlat = StyleBoxFlat.new()
	status_style.bg_color = Color("#181d28")
	status_style.border_color = Color("#16a34a")
	status_style.set_border_width_all(1)
	status_style.set_corner_radius_all(3)
	status_style.set_content_margin_all(6)
	status_panel.add_theme_stylebox_override("panel", status_style)
	card_vbox.add_child(status_panel)

	status_pill_label = Label.new()
	status_pill_label.text = "● STATION STATUS: READY FOR LAUNCH"
	status_pill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_pill_label.add_theme_font_size_override("font_size", 11)
	status_pill_label.add_theme_color_override("font_color", Color("#4ade80"))
	status_panel.add_child(status_pill_label)

	var separator: HSeparator = HSeparator.new()
	separator.add_theme_constant_override("separation", 10)
	card_vbox.add_child(separator)

	var button_vbox: VBoxContainer = VBoxContainer.new()
	button_vbox.add_theme_constant_override("separation", 12)
	card_vbox.add_child(button_vbox)

	start_btn = Button.new()
	start_btn.text = "🚀  START MISSION"
	start_btn.custom_minimum_size = Vector2(0, 48)
	start_btn.add_theme_font_size_override("font_size", 15)
	_style_primary_btn(start_btn)
	start_btn.pressed.connect(_on_start_btn_pressed)
	button_vbox.add_child(start_btn)

	restart_btn = Button.new()
	restart_btn.text = "🔄  RESTART MISSION (SOL 1)"
	restart_btn.custom_minimum_size = Vector2(0, 42)
	restart_btn.add_theme_font_size_override("font_size", 13)
	_style_secondary_btn(restart_btn)
	restart_btn.pressed.connect(_on_restart_btn_pressed)
	restart_btn.visible = false
	button_vbox.add_child(restart_btn)

	settings_btn = Button.new()
	settings_btn.text = "⚙️  GAME SETTINGS"
	settings_btn.custom_minimum_size = Vector2(0, 44)
	settings_btn.add_theme_font_size_override("font_size", 13)
	_style_secondary_btn(settings_btn)
	settings_btn.pressed.connect(_on_settings_btn_pressed)
	button_vbox.add_child(settings_btn)

	quit_btn = Button.new()
	quit_btn.text = "⏻  QUIT GAME"
	quit_btn.custom_minimum_size = Vector2(0, 40)
	quit_btn.add_theme_font_size_override("font_size", 13)
	_style_danger_btn(quit_btn)
	quit_btn.pressed.connect(_on_quit_btn_pressed)
	button_vbox.add_child(quit_btn)

	telemetry_chips_hbox = HBoxContainer.new()
	telemetry_chips_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	telemetry_chips_hbox.add_theme_constant_override("separation", 8)
	card_vbox.add_child(telemetry_chips_hbox)

	var tech_font: Font = load("res://assets/fonts/tech_font.tres") as Font
	var chips_data = [
		"🌡️ -63°C MEAN",
		"💨 14.2 m/s DUST",
		"🛰️ ODYSSEY OK"
	]
	for chip_text in chips_data:
		var chip_panel: PanelContainer = PanelContainer.new()
		var chip_style: StyleBoxFlat = StyleBoxFlat.new()
		chip_style.bg_color = Color("#181d28")
		chip_style.border_color = Color("#262e3d")
		chip_style.set_border_width_all(1)
		chip_style.set_corner_radius_all(2)
		chip_style.set_content_margin_all(4)
		chip_panel.add_theme_stylebox_override("panel", chip_style)
		var chip_label: Label = Label.new()
		chip_label.text = chip_text
		if tech_font:
			chip_label.add_theme_font_override("font", tech_font)
		chip_label.add_theme_font_size_override("font_size", 10)
		chip_label.add_theme_color_override("font_color", Color("#93c5fd"))
		chip_panel.add_child(chip_label)
		telemetry_chips_hbox.add_child(chip_panel)

	var footer_label: Label = Label.new()
	footer_label.text = "NASA SPoRTS & Curiosity Telemetry Archive • Godot 4.7"
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_label.add_theme_font_size_override("font_size", 10)
	footer_label.add_theme_color_override("font_color", Color("#6e7681"))
	card_vbox.add_child(footer_label)

func _build_settings_card() -> void:
	# building all this ui in code because scenes are for cowards
	settings_card = PanelContainer.new()
	settings_card.custom_minimum_size = Vector2(500, 540)
	settings_card.visible = false

	var settings_style: StyleBoxFlat = StyleBoxFlat.new()
	settings_style.bg_color = Color("#12161f")
	settings_style.border_color = Color("#333e52")
	settings_style.set_border_width_all(1)
	settings_style.set_corner_radius_all(4)
	settings_style.set_content_margin_all(26)
	settings_style.shadow_color = Color(0.0, 0.0, 0.0, 0.7)
	settings_style.shadow_size = 20
	settings_card.add_theme_stylebox_override("panel", settings_style)
	center_container.add_child(settings_card)

	var settings_vbox: VBoxContainer = VBoxContainer.new()
	settings_vbox.add_theme_constant_override("separation", 14)
	settings_card.add_child(settings_vbox)

	var header_vbox: VBoxContainer = VBoxContainer.new()
	header_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	header_vbox.add_theme_constant_override("separation", 3)
	settings_vbox.add_child(header_vbox)

	var settings_title: Label = Label.new()
	settings_title.text = "⚙️ GAME SETTINGS"
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_title.add_theme_font_size_override("font_size", 20)
	settings_title.add_theme_color_override("font_color", Color("#60a5fa"))
	header_vbox.add_child(settings_title)

	var settings_subtitle: Label = Label.new()
	settings_subtitle.text = "Outpost Simulation & Performance Configuration"
	settings_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_subtitle.add_theme_font_size_override("font_size", 11)
	settings_subtitle.add_theme_color_override("font_color", Color("#8b949e"))
	header_vbox.add_child(settings_subtitle)

	settings_vbox.add_child(HSeparator.new())

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 310)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	settings_vbox.add_child(scroll)

	var sections_vbox: VBoxContainer = VBoxContainer.new()
	sections_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sections_vbox.add_theme_constant_override("separation", 14)
	scroll.add_child(sections_vbox)

	_add_settings_section(sections_vbox, "🖥️ Graphics & Shaders", [
		{"label": "Renderer Target", "value": "Mobile Vulkan / D3D12 (Active)"},
		{"label": "Atmospheric ACES Tonemap", "value": "Filmic Enabled"},
		{"label": "Martian Dust Particle Density", "value": "High (320 Streams + 180 Motes)"},
		{"label": "Horizon Mountain Amphitheater", "value": "168 Jagged Rock Peaks (0 Gaps)"}
	])

	_add_audio_settings_section(sections_vbox)

	_add_settings_section(sections_vbox, "🎮 Camera & Outpost Controls", [
		{"label": "Default Orbit Zoom", "value": "1.0x (Calibrated)"},
		{"label": "Orbit Camera Drag Controls", "value": "Mouse Left-Drag / Touch Drag"},
		{"label": "Ares Rover Containment Geofence", "value": "Active (26.5m Dome Fence)"}
	])

	settings_vbox.add_child(HSeparator.new())

	var back_btn: Button = Button.new()
	back_btn.text = "← BACK TO MENU"
	back_btn.custom_minimum_size = Vector2(0, 42)
	back_btn.add_theme_font_size_override("font_size", 13)
	_style_secondary_btn(back_btn)
	back_btn.pressed.connect(_on_back_from_settings_pressed)
	settings_vbox.add_child(back_btn)

func _add_settings_section(parent: VBoxContainer, title: String, rows: Array) -> void:
	var section_panel: PanelContainer = PanelContainer.new()
	var section_style: StyleBoxFlat = StyleBoxFlat.new()
	section_style.bg_color = Color("#181d28")
	section_style.border_color = Color("#262e3d")
	section_style.set_border_width_all(1)
	section_style.set_corner_radius_all(3)
	section_style.set_content_margin_all(12)
	section_panel.add_theme_stylebox_override("panel", section_style)
	parent.add_child(section_panel)

	var section_vbox: VBoxContainer = VBoxContainer.new()
	section_vbox.add_theme_constant_override("separation", 8)
	section_panel.add_child(section_vbox)

	var title_lbl: Label = Label.new()
	title_lbl.text = title
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color("#e6edf3"))
	section_vbox.add_child(title_lbl)

	for row in rows:
		var row_hbox: HBoxContainer = HBoxContainer.new()
		var row_label: Label = Label.new()
		row_label.text = row["label"]
		row_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_label.add_theme_font_size_override("font_size", 11)
		row_label.add_theme_color_override("font_color", Color("#8b949e"))
		row_hbox.add_child(row_label)

		var value_label: Label = Label.new()
		value_label.text = row["value"]
		value_label.add_theme_font_size_override("font_size", 11)
		value_label.add_theme_color_override("font_color", Color("#60a5fa"))
		row_hbox.add_child(value_label)
		section_vbox.add_child(row_hbox)

func _add_audio_settings_section(parent: VBoxContainer) -> void:
	var section_panel: PanelContainer = PanelContainer.new()
	var section_style: StyleBoxFlat = StyleBoxFlat.new()
	section_style.bg_color = Color("#181d28")
	section_style.border_color = Color("#262e3d")
	section_style.set_border_width_all(1)
	section_style.set_corner_radius_all(3)
	section_style.set_content_margin_all(14)
	section_panel.add_theme_stylebox_override("panel", section_style)
	parent.add_child(section_panel)

	var section_vbox: VBoxContainer = VBoxContainer.new()
	section_vbox.add_theme_constant_override("separation", 12)
	section_panel.add_child(section_vbox)

	var title_lbl: Label = Label.new()
	title_lbl.text = "🔊 Audio Configuration & Volumes"
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color("#e6edf3"))
	section_vbox.add_child(title_lbl)

	var master_controls = _create_volume_row(
		section_vbox, "🎚️ Master Volume",
		func(value: float):
			var audio_manager = get_node_or_null("/root/AudioManager")
			if audio_manager and audio_manager.has_method("set_master_volume"):
				audio_manager.set_master_volume(value),
		func() -> bool:
			var audio_manager = get_node_or_null("/root/AudioManager")
			return audio_manager.toggle_master_mute() if audio_manager and audio_manager.has_method("toggle_master_mute") else false
	)
	master_slider = master_controls["slider"]
	master_mute_btn = master_controls["mute_btn"]
	master_val_label = master_controls["val_label"]

	var ambient_controls = _create_volume_row(
		section_vbox, "🌪️ Ambient Soundscape",
		func(value: float):
			var audio_manager = get_node_or_null("/root/AudioManager")
			if audio_manager and audio_manager.has_method("set_ambient_volume"):
				audio_manager.set_ambient_volume(value),
		func() -> bool:
			var audio_manager = get_node_or_null("/root/AudioManager")
			return audio_manager.toggle_ambient_mute() if audio_manager and audio_manager.has_method("toggle_ambient_mute") else false
	)
	ambient_slider = ambient_controls["slider"]
	ambient_mute_btn = ambient_controls["mute_btn"]
	ambient_val_label = ambient_controls["val_label"]

	var sfx_controls = _create_volume_row(
		section_vbox, "⚡ Sound Effects (SFX)",
		func(value: float):
			var audio_manager = get_node_or_null("/root/AudioManager")
			if audio_manager and audio_manager.has_method("set_sfx_volume"):
				audio_manager.set_sfx_volume(value),
		func() -> bool:
			var audio_manager = get_node_or_null("/root/AudioManager")
			return audio_manager.toggle_sfx_mute() if audio_manager and audio_manager.has_method("toggle_sfx_mute") else false
	)
	sfx_slider = sfx_controls["slider"]
	sfx_mute_btn = sfx_controls["mute_btn"]
	sfx_val_label = sfx_controls["val_label"]

func _create_volume_row(parent: VBoxContainer, label_text: String, on_slider_change: Callable, on_mute_toggle: Callable) -> Dictionary:
	var row_vbox: VBoxContainer = VBoxContainer.new()
	row_vbox.add_theme_constant_override("separation", 4)
	parent.add_child(row_vbox)

	var top_hbox: HBoxContainer = HBoxContainer.new()
	row_vbox.add_child(top_hbox)

	var name_label: Label = Label.new()
	name_label.text = label_text
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color("#c9d1d9"))
	top_hbox.add_child(name_label)

	var value_label: Label = Label.new()
	value_label.text = "100%"
	var tech_font: Font = load("res://assets/fonts/tech_font.tres") as Font
	if tech_font:
		value_label.add_theme_font_override("font", tech_font)
	value_label.add_theme_font_size_override("font_size", 11)
	value_label.add_theme_color_override("font_color", Color("#60a5fa"))
	top_hbox.add_child(value_label)

	var bottom_hbox: HBoxContainer = HBoxContainer.new()
	bottom_hbox.add_theme_constant_override("separation", 10)
	row_vbox.add_child(bottom_hbox)

	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = 1.0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(160, 24)
	bottom_hbox.add_child(slider)

	var mute_btn: Button = Button.new()
	mute_btn.text = "🔊 Mute"
	mute_btn.custom_minimum_size = Vector2(74, 28)
	mute_btn.add_theme_font_size_override("font_size", 11)
	bottom_hbox.add_child(mute_btn)

	_update_mute_btn_style(mute_btn, false, value_label, 1.0)

	slider.value_changed.connect(func(value: float):
		on_slider_change.call(value)
		var audio_manager = get_node_or_null("/root/AudioManager")
		var is_muted: bool = false
		if label_text.contains("Master"):
			is_muted = audio_manager.is_master_muted() if audio_manager else false
		elif label_text.contains("Ambient"):
			is_muted = audio_manager.is_ambient_muted() if audio_manager else false
		elif label_text.contains("SFX"):
			is_muted = audio_manager.is_sfx_muted() if audio_manager else false
		_update_mute_btn_style(mute_btn, is_muted, value_label, value)
	)

	mute_btn.pressed.connect(func():
		var new_muted: bool = on_mute_toggle.call()
		_update_mute_btn_style(mute_btn, new_muted, value_label, slider.value)
	)

	return {
		"slider": slider,
		"mute_btn": mute_btn,
		"val_label": value_label
	}

func _update_mute_btn_style(button: Button, is_muted: bool, value_label: Label, volume: float) -> void:
	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.set_corner_radius_all(2)
	button_style.set_content_margin_all(4)
	if is_muted:
		button_style.bg_color = Color("#2a1215")
		button_style.border_color = Color("#dc2626")
		button_style.set_border_width_all(1)
		button.text = "🔇 Muted"
		button.add_theme_color_override("font_color", Color("#fca5a5"))
		value_label.text = "MUTED"
		value_label.add_theme_color_override("font_color", Color("#f87171"))
	else:
		button_style.bg_color = Color("#1e2533")
		button_style.border_color = Color("#333e52")
		button_style.set_border_width_all(1)
		button.text = "🔊 Mute"
		button.add_theme_color_override("font_color", Color("#93c5fd"))
		value_label.text = str(int(round(volume * 100.0))) + "%"
		value_label.add_theme_color_override("font_color", Color("#60a5fa"))
	button.add_theme_stylebox_override("normal", button_style)
	var hover_style = button_style.duplicate()
	hover_style.bg_color = button_style.bg_color.lightened(0.15)
	button.add_theme_stylebox_override("hover", hover_style)

func _sync_audio_settings() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if not audio_manager:
		return

	# blocking signals here or it loops forever probably
	if master_slider and master_mute_btn and master_val_label:
		var master_volume = audio_manager.get_master_volume() if audio_manager.has_method("get_master_volume") else 1.0
		var master_muted = audio_manager.is_master_muted() if audio_manager.has_method("is_master_muted") else false
		master_slider.set_value_no_signal(master_volume)
		_update_mute_btn_style(master_mute_btn, master_muted, master_val_label, master_volume)

	if ambient_slider and ambient_mute_btn and ambient_val_label:
		var ambient_volume = audio_manager.get_ambient_volume() if audio_manager.has_method("get_ambient_volume") else 1.0
		var ambient_muted = audio_manager.is_ambient_muted() if audio_manager.has_method("is_ambient_muted") else false
		ambient_slider.set_value_no_signal(ambient_volume)
		_update_mute_btn_style(ambient_mute_btn, ambient_muted, ambient_val_label, ambient_volume)

	if sfx_slider and sfx_mute_btn and sfx_val_label:
		var sfx_volume = audio_manager.get_sfx_volume() if audio_manager.has_method("get_sfx_volume") else 1.0
		var sfx_muted = audio_manager.is_sfx_muted() if audio_manager.has_method("is_sfx_muted") else false
		sfx_slider.set_value_no_signal(sfx_volume)
		_update_mute_btn_style(sfx_mute_btn, sfx_muted, sfx_val_label, sfx_volume)

func _style_primary_btn(button: Button) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color("#ea580c")
	normal.set_corner_radius_all(3)
	normal.set_content_margin_all(10)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("#f97316")
	var pressed: StyleBoxFlat = normal.duplicate()
	pressed.bg_color = Color("#c2410c")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#ffffff"))

func _style_secondary_btn(button: Button) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color("#181d28")
	normal.border_color = Color("#333e52")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.set_content_margin_all(10)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("#202736")
	hover.border_color = Color("#60a5fa")
	var pressed: StyleBoxFlat = normal.duplicate()
	pressed.bg_color = Color("#12161f")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#e6edf3"))

func _style_danger_btn(button: Button) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color("#1f1315")
	normal.border_color = Color("#7f1d1d")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.set_content_margin_all(8)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color("#450a0a")
	hover.border_color = Color("#ef4444")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", Color("#fca5a5"))

func show_main_menu(in_game_mode: bool = false) -> void:
	is_in_game = in_game_mode
	visible = true
	menu_card.visible = true
	settings_card.visible = false

	var audio_manager = get_node_or_null("/root/AudioManager")
	if is_in_game:
		if bg_texture_rect:
			bg_texture_rect.visible = false
		if bg_vignette:
			bg_vignette.visible = false
		if overlay_bg:
			overlay_bg.visible = true
		if top_telemetry_bar:
			top_telemetry_bar.visible = false
		if bottom_credit_bar:
			bottom_credit_bar.visible = false
		if telemetry_chips_hbox:
			telemetry_chips_hbox.visible = false

		start_btn.text = "▶  RESUME MISSION"
		restart_btn.visible = true
		quit_btn.text = "🚪  EXIT TO MENU"
		_style_secondary_btn(quit_btn)

		status_pill_label.text = "● SIMULATION PAUSED"
		status_pill_label.add_theme_color_override("font_color", Color("#eab308"))

		if audio_manager:
			if audio_manager.has_method("stop_menu_music"):
				audio_manager.stop_menu_music()
			if audio_manager.has_method("pause_ambience"):
				audio_manager.pause_ambience()
	else:
		if bg_texture_rect:
			bg_texture_rect.visible = true
		if bg_vignette:
			bg_vignette.visible = true
		if overlay_bg:
			overlay_bg.visible = false
		if top_telemetry_bar:
			top_telemetry_bar.visible = true
		if bottom_credit_bar:
			bottom_credit_bar.visible = true
		if telemetry_chips_hbox:
			telemetry_chips_hbox.visible = true

		start_btn.text = "🚀  START MISSION"
		restart_btn.visible = false
		quit_btn.text = "⏻  QUIT GAME"
		_style_danger_btn(quit_btn)

		status_pill_label.text = "● STATION STATUS: READY FOR LAUNCH"
		status_pill_label.add_theme_color_override("font_color", Color("#4ade80"))

		if audio_manager:
			if audio_manager.has_method("stop_ambience"):
				audio_manager.stop_ambience()
			if audio_manager.has_method("play_menu_music"):
				audio_manager.play_menu_music()

func hide_menu() -> void:
	visible = false

func show_settings() -> void:
	visible = true
	menu_card.visible = false
	settings_card.visible = true

	if is_in_game:
		if bg_texture_rect:
			bg_texture_rect.visible = false
		if bg_vignette:
			bg_vignette.visible = false
		if overlay_bg:
			overlay_bg.visible = true
		if top_telemetry_bar:
			top_telemetry_bar.visible = false
		if bottom_credit_bar:
			bottom_credit_bar.visible = false
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("pause_ambience"):
			audio_manager.pause_ambience()
	else:
		if bg_texture_rect:
			bg_texture_rect.visible = true
		if bg_vignette:
			bg_vignette.visible = true
		if overlay_bg:
			overlay_bg.visible = false
		if top_telemetry_bar:
			top_telemetry_bar.visible = false
		if bottom_credit_bar:
			bottom_credit_bar.visible = false

	_sync_audio_settings()
	settings_opened.emit()

func hide_settings() -> void:
	settings_card.visible = false
	menu_card.visible = true
	if not is_in_game:
		if top_telemetry_bar:
			top_telemetry_bar.visible = true
		if bottom_credit_bar:
			bottom_credit_bar.visible = true
	settings_closed.emit()

func toggle_menu() -> void:
	if visible:
		hide_menu()
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("resume_gameplay"):
			audio_manager.resume_gameplay()
		resume_game_requested.emit()
	else:
		show_main_menu(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if visible:
				if settings_card.visible:
					hide_settings()
				elif is_in_game:
					hide_menu()
					var audio_manager = get_node_or_null("/root/AudioManager")
					if audio_manager and audio_manager.has_method("resume_gameplay"):
						audio_manager.resume_gameplay()
					resume_game_requested.emit()
			elif is_in_game:
				show_main_menu(true)

func _on_start_btn_pressed() -> void:
	hide_menu()
	var audio_manager = get_node_or_null("/root/AudioManager")
	if is_in_game:
		if audio_manager and audio_manager.has_method("resume_gameplay"):
			audio_manager.resume_gameplay()
		resume_game_requested.emit()
	else:
		is_in_game = true
		if audio_manager and audio_manager.has_method("start_gameplay"):
			audio_manager.start_gameplay()
		start_game_requested.emit()

func _on_restart_btn_pressed() -> void:
	hide_menu()
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("start_gameplay"):
		audio_manager.start_gameplay()
	restart_game_requested.emit()

func _on_settings_btn_pressed() -> void:
	show_settings()

func _on_back_from_settings_pressed() -> void:
	hide_settings()

func _on_quit_btn_pressed() -> void:
	if is_in_game:
		exit_to_menu_requested.emit()
		show_main_menu(false)
	else:
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager:
			if audio_manager.has_method("stop_menu_music"):
				audio_manager.stop_menu_music()
			if audio_manager.has_method("stop_ambience"):
				audio_manager.stop_ambience()
		quit_game_requested.emit()
		get_tree().quit()
