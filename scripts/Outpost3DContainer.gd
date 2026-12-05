extends Control

var viewport_container: SubViewportContainer
var sub_viewport: SubViewport
var outpost_3d: Node3D

var hint_pill: PanelContainer
var hint_label: Label

var zoom_pill: PanelContainer
var zoom_in_btn: Button
var zoom_out_btn: Button
var follow_rover_btn: Button
var reset_cam_btn: Button
var zoom_label: Label

var telemetry_banner: PanelContainer
var telemetry_label: Label
var telemetry_header_label: Label
var telemetry_timer: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(0, 220)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()
	resized.connect(_update_telemetry_layout)
	_update_telemetry_layout()

func _build_ui() -> void:
	viewport_container = SubViewportContainer.new()
	viewport_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.gui_input.connect(_on_viewport_gui_input)
	add_child(viewport_container)

	sub_viewport = SubViewport.new()
	sub_viewport.name = "SubViewport3D"
	sub_viewport.handle_input_locally = true
	sub_viewport.gui_disable_input = false
	sub_viewport.physics_object_picking = true
	viewport_container.add_child(sub_viewport)

	var outpost_scene: PackedScene = load("res://scenes/Outpost3D.tscn")
	if outpost_scene:
		outpost_3d = outpost_scene.instantiate()
		sub_viewport.add_child(outpost_3d)
		if outpost_3d.has_signal("module_interacted"):
			outpost_3d.module_interacted.connect(_on_module_interacted)
		if outpost_3d.has_signal("zoom_changed"):
			outpost_3d.zoom_changed.connect(_on_zoom_changed)
			_on_zoom_changed(72.0, 24.0, 72.0)
		if outpost_3d.has_signal("rover_follow_changed"):
			outpost_3d.rover_follow_changed.connect(_on_rover_follow_changed)

	hint_pill = PanelContainer.new()
	hint_pill.position = Vector2(12, 12)
	var hint_style: StyleBoxFlat = StyleBoxFlat.new()
	hint_style.bg_color = Color(0.071, 0.086, 0.122, 0.88)
	hint_style.border_color = Color("#262e3d")
	hint_style.set_border_width_all(1)
	hint_style.set_corner_radius_all(3)
	hint_style.set_content_margin_all(8)
	hint_pill.add_theme_stylebox_override("panel", hint_style)
	add_child(hint_pill)

	var hint_hbox: HBoxContainer = HBoxContainer.new()
	hint_hbox.add_theme_constant_override("separation", 6)
	hint_pill.add_child(hint_hbox)

	var icon_label: Label = Label.new()
	icon_label.text = "🪐"
	icon_label.add_theme_font_size_override("font_size", 12)
	hint_hbox.add_child(icon_label)

	hint_label = Label.new()
	hint_label.text = "Drag to Orbit • R-Click/2-Finger Pan • Scroll to Area • 🚜 Rover Cam"
	hint_label.add_theme_font_size_override("font_size", 11)
	hint_label.add_theme_color_override("font_color", Color("#93c5fd"))
	hint_hbox.add_child(hint_label)

	zoom_pill = PanelContainer.new()
	zoom_pill.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	zoom_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	zoom_pill.position = Vector2(-12, 12)

	var zoom_panel_style: StyleBoxFlat = StyleBoxFlat.new()
	zoom_panel_style.bg_color = Color(0.071, 0.086, 0.122, 0.90)
	zoom_panel_style.border_color = Color("#333e52")
	zoom_panel_style.set_border_width_all(1)
	zoom_panel_style.set_corner_radius_all(3)
	zoom_panel_style.set_content_margin_all(4)
	zoom_pill.add_theme_stylebox_override("panel", zoom_panel_style)
	add_child(zoom_pill)

	var zoom_hbox: HBoxContainer = HBoxContainer.new()
	zoom_hbox.add_theme_constant_override("separation", 4)
	zoom_pill.add_child(zoom_hbox)

	zoom_out_btn = _create_hud_btn("🔍−", "Zoom Out")
	zoom_out_btn.pressed.connect(func(): _on_zoom_btn_pressed(-1))
	zoom_hbox.add_child(zoom_out_btn)

	zoom_label = Label.new()
	zoom_label.text = " 1.0x "
	zoom_label.add_theme_font_size_override("font_size", 11)
	zoom_label.add_theme_color_override("font_color", Color("#60a5fa"))
	zoom_hbox.add_child(zoom_label)

	zoom_in_btn = _create_hud_btn("🔍+", "Zoom In")
	zoom_in_btn.pressed.connect(func(): _on_zoom_btn_pressed(1))
	zoom_hbox.add_child(zoom_in_btn)

	follow_rover_btn = _create_hud_btn("🚜", "Follow Rover (Track movement)")
	follow_rover_btn.pressed.connect(_on_follow_rover_pressed)
	zoom_hbox.add_child(follow_rover_btn)

	reset_cam_btn = _create_hud_btn("⟲", "Reset View")
	reset_cam_btn.pressed.connect(_on_reset_cam_pressed)
	zoom_hbox.add_child(reset_cam_btn)

	telemetry_banner = PanelContainer.new()
	telemetry_banner.anchor_left = 0.5
	telemetry_banner.anchor_right = 0.5
	telemetry_banner.anchor_top = 1.0
	telemetry_banner.anchor_bottom = 1.0
	telemetry_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	telemetry_banner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	telemetry_banner.visible = false

	var telemetry_style: StyleBoxFlat = StyleBoxFlat.new()
	telemetry_style.bg_color = Color(0.071, 0.086, 0.122, 0.96)
	telemetry_style.border_color = Color("#3b82f6")
	telemetry_style.set_border_width_all(1)
	telemetry_style.set_corner_radius_all(3)
	telemetry_style.content_margin_left = 12
	telemetry_style.content_margin_right = 10
	telemetry_style.content_margin_top = 8
	telemetry_style.content_margin_bottom = 8
	telemetry_banner.add_theme_stylebox_override("panel", telemetry_style)
	add_child(telemetry_banner)

	var telemetry_hbox: HBoxContainer = HBoxContainer.new()
	telemetry_hbox.add_theme_constant_override("separation", 8)
	telemetry_banner.add_child(telemetry_hbox)

	var telemetry_vbox: VBoxContainer = VBoxContainer.new()
	telemetry_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	telemetry_vbox.add_theme_constant_override("separation", 2)
	telemetry_hbox.add_child(telemetry_vbox)

	var mono_font: SystemFont = SystemFont.new()
	mono_font.font_names = PackedStringArray(["monospace", "Consolas", "Courier New", "Courier", "DejaVu Sans Mono"])

	telemetry_header_label = Label.new()
	telemetry_header_label.text = "🛰️ OUTPOST TELEMETRY"
	telemetry_header_label.add_theme_font_override("font", mono_font)
	telemetry_header_label.add_theme_font_size_override("font_size", 11)
	telemetry_header_label.add_theme_color_override("font_color", Color("#60a5fa"))
	telemetry_vbox.add_child(telemetry_header_label)

	telemetry_label = Label.new()
	telemetry_label.text = "Module Telemetry"
	telemetry_label.add_theme_font_override("font", mono_font)
	telemetry_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	telemetry_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	telemetry_label.add_theme_font_size_override("font_size", 11)
	telemetry_label.add_theme_color_override("font_color", Color("#e6edf3"))
	telemetry_vbox.add_child(telemetry_label)

	var close_button: Button = Button.new()
	close_button.text = "✕"
	close_button.tooltip_text = "Dismiss Telemetry"
	close_button.custom_minimum_size = Vector2(22, 22)
	close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_button.add_theme_font_size_override("font_size", 11)
	close_button.focus_mode = Control.FOCUS_NONE

	var close_button_style: StyleBoxFlat = StyleBoxFlat.new()
	close_button_style.bg_color = Color("#181d28")
	close_button_style.border_color = Color("#333e52")
	close_button_style.set_border_width_all(1)
	close_button_style.set_corner_radius_all(2)
	close_button.add_theme_stylebox_override("normal", close_button_style)
	var close_hover_style: StyleBoxFlat = close_button_style.duplicate()
	close_hover_style.bg_color = Color("#991b1b")
	close_hover_style.border_color = Color("#ef4444")
	close_button.add_theme_stylebox_override("hover", close_hover_style)
	close_button.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
		_dismiss_telemetry()
	)
	telemetry_hbox.add_child(close_button)

func _create_hud_btn(button_text: String, tooltip: String) -> Button:
	var button: Button = Button.new()
	button.text = button_text
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(34, 30)
	button.add_theme_font_size_override("font_size", 12)

	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.bg_color = Color("#181d28")
	button_style.border_color = Color("#333e52")
	button_style.set_border_width_all(1)
	button_style.set_corner_radius_all(2)
	button.add_theme_stylebox_override("normal", button_style)

	var hover_style: StyleBoxFlat = button_style.duplicate()
	hover_style.bg_color = Color("#202736")
	hover_style.border_color = Color("#60a5fa")
	button.add_theme_stylebox_override("hover", hover_style)

	button.pressed.connect(func():
		var audio_manager = get_node_or_null("/root/AudioManager")
		if audio_manager and audio_manager.has_method("play_button_sound"):
			audio_manager.play_button_sound()
	)
	return button

func _process(delta: float) -> void:
	if telemetry_timer > 0.0:
		telemetry_timer -= delta
		if telemetry_timer <= 0.0:
			var tween: Tween = create_tween()
			tween.tween_property(telemetry_banner, "modulate:a", 0.0, 0.4)
			tween.tween_callback(func(): telemetry_banner.visible = false)

func _on_viewport_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			if outpost_3d and outpost_3d.has_method("zoom_in_at"):
				outpost_3d.zoom_in_at(event.position, 4.0)
				accept_event()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if outpost_3d and outpost_3d.has_method("zoom_out_at"):
				outpost_3d.zoom_out_at(event.position, 4.0)
				accept_event()

func _on_zoom_btn_pressed(direction: int) -> void:
	if outpost_3d == null:
		return
	if direction > 0 and outpost_3d.has_method("zoom_in"):
		outpost_3d.zoom_in(4.0)
	elif direction < 0 and outpost_3d.has_method("zoom_out"):
		outpost_3d.zoom_out(4.0)

func _on_follow_rover_pressed() -> void:
	if outpost_3d and outpost_3d.has_method("toggle_follow_rover"):
		outpost_3d.toggle_follow_rover()

func _on_rover_follow_changed(is_following: bool) -> void:
	if follow_rover_btn:
		if is_following:
			follow_rover_btn.tooltip_text = "Stop Following Rover (Currently Tracking)"
			var active_style: StyleBoxFlat = StyleBoxFlat.new()
			active_style.bg_color = Color("#1d4ed8")
			active_style.border_color = Color("#60a5fa")
			active_style.set_border_width_all(2)
			active_style.set_corner_radius_all(2)
			follow_rover_btn.add_theme_stylebox_override("normal", active_style)
		else:
			follow_rover_btn.tooltip_text = "Follow Rover (Track movement)"
			var normal_style: StyleBoxFlat = StyleBoxFlat.new()
			normal_style.bg_color = Color("#181d28")
			normal_style.border_color = Color("#333e52")
			normal_style.set_border_width_all(1)
			normal_style.set_corner_radius_all(2)
			follow_rover_btn.add_theme_stylebox_override("normal", normal_style)

func _on_reset_cam_pressed() -> void:
	if outpost_3d and outpost_3d.has_method("reset_camera"):
		outpost_3d.reset_camera()

func _on_zoom_changed(current_distance: float, _min_distance: float, _max_distance: float) -> void:
	if zoom_label:
		var ratio: float = 72.0 / maxf(current_distance, 0.1)
		zoom_label.text = " " + str(snappedf(ratio, 0.1)) + "x "

func _update_telemetry_layout() -> void:
	if telemetry_banner == null:
		return
	# centering this banner manually because anchors hate me
	var available_width: float = maxf(size.x - 32.0, 100.0)
	var banner_width: float = minf(available_width, 520.0)

	telemetry_banner.anchor_left = 0.5
	telemetry_banner.anchor_right = 0.5
	telemetry_banner.anchor_top = 1.0
	telemetry_banner.anchor_bottom = 1.0
	telemetry_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	telemetry_banner.grow_vertical = Control.GROW_DIRECTION_BEGIN

	telemetry_banner.custom_minimum_size = Vector2(banner_width, 0)
	telemetry_banner.offset_left = -banner_width * 0.5
	telemetry_banner.offset_right = banner_width * 0.5
	telemetry_banner.offset_bottom = -12.0
	telemetry_banner.offset_top = 0.0
	telemetry_banner.pivot_offset = Vector2(banner_width * 0.5, 30.0)

func _dismiss_telemetry() -> void:
	telemetry_timer = 0.0
	if telemetry_banner and telemetry_banner.visible:
		var tween: Tween = create_tween()
		tween.tween_property(telemetry_banner, "modulate:a", 0.0, 0.2)
		tween.tween_callback(func(): telemetry_banner.visible = false)

func _on_module_interacted(module_name: String, status_text: String) -> void:
	if telemetry_header_label:
		if module_name != "":
			telemetry_header_label.text = "🛰️ " + module_name.to_upper()
		else:
			telemetry_header_label.text = "🛰️ OUTPOST TELEMETRY"
	telemetry_label.text = status_text
	_update_telemetry_layout()
	telemetry_banner.visible = true
	telemetry_banner.modulate.a = 1.0
	telemetry_timer = 5.0

	telemetry_banner.scale = Vector2(0.95, 0.95)
	var tween: Tween = create_tween()
	tween.tween_property(telemetry_banner, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK)
