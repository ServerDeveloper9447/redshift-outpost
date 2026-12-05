extends Control

enum LayoutMode { DESKTOP_SPLIT, MOBILE_STACK, UNINITIALIZED }

var current_mode: LayoutMode = LayoutMode.UNINITIALIZED

var main_margin: MarginContainer
var desktop_hbox: HBoxContainer
var desktop_left_vbox: VBoxContainer
var desktop_right_vbox: VBoxContainer

var mobile_scroll: ScrollContainer
var mobile_vbox: VBoxContainer

var dashboard: Control
var event_card: Control
var end_summary: Control
var nasa_modal: Control
var vocab_modal: Control
var main_menu: Control

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_base_ui()
	_connect_subsystems()

	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_update_responsive_layout()

	if main_menu and main_menu.has_method("show_main_menu"):
		main_menu.show_main_menu(false)

func _build_base_ui() -> void:
	var background: ColorRect = ColorRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.color = Color("#0b0e14")
	add_child(background)

	main_margin = MarginContainer.new()
	main_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_margin.add_theme_constant_override("margin_left", 10)
	main_margin.add_theme_constant_override("margin_right", 10)
	main_margin.add_theme_constant_override("margin_top", 8)
	main_margin.add_theme_constant_override("margin_bottom", 8)
	add_child(main_margin)

	desktop_hbox = HBoxContainer.new()
	desktop_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	desktop_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desktop_hbox.add_theme_constant_override("separation", 12)
	main_margin.add_child(desktop_hbox)

	desktop_left_vbox = VBoxContainer.new()
	desktop_left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desktop_left_vbox.size_flags_stretch_ratio = 1.35
	desktop_hbox.add_child(desktop_left_vbox)

	desktop_right_vbox = VBoxContainer.new()
	desktop_right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desktop_right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desktop_right_vbox.size_flags_stretch_ratio = 1.0
	desktop_hbox.add_child(desktop_right_vbox)

	mobile_scroll = ScrollContainer.new()
	mobile_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	mobile_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mobile_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mobile_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mobile_scroll.visible = false
	main_margin.add_child(mobile_scroll)

	mobile_vbox = VBoxContainer.new()
	mobile_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mobile_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mobile_vbox.add_theme_constant_override("separation", 10)
	mobile_scroll.add_child(mobile_vbox)

	var dashboard_scene: PackedScene = load("res://scenes/SolDashboard.tscn")
	if dashboard_scene:
		dashboard = dashboard_scene.instantiate()

	var event_scene: PackedScene = load("res://scenes/EventCard.tscn")
	if event_scene:
		event_card = event_scene.instantiate()

	var end_scene: PackedScene = load("res://scenes/EndSummary.tscn")
	if end_scene:
		end_summary = end_scene.instantiate()
		add_child(end_summary)

	var nasa_scene: PackedScene = load("res://scenes/NasaDataModal.tscn")
	if nasa_scene:
		nasa_modal = nasa_scene.instantiate()
		add_child(nasa_modal)

	var vocab_scene: PackedScene = load("res://scenes/VocabModal.tscn")
	if vocab_scene:
		vocab_modal = vocab_scene.instantiate()
		add_child(vocab_modal)

	var menu_scene: PackedScene = load("res://scenes/MainMenu.tscn")
	if menu_scene:
		main_menu = menu_scene.instantiate()
		add_child(main_menu)

func _update_responsive_layout() -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var is_desktop: bool = (viewport_size.x >= 920.0 and viewport_size.x / maxf(viewport_size.y, 1.0) >= 1.15)

	if is_desktop and current_mode != LayoutMode.DESKTOP_SPLIT:
		_apply_desktop_layout()
	elif not is_desktop and current_mode != LayoutMode.MOBILE_STACK:
		_apply_mobile_layout()
	elif current_mode == LayoutMode.UNINITIALIZED:
		if is_desktop:
			_apply_desktop_layout()
		else:
			_apply_mobile_layout()

func _apply_desktop_layout() -> void:
	current_mode = LayoutMode.DESKTOP_SPLIT
	mobile_scroll.visible = false
	desktop_hbox.visible = true

	# moving nodes around because godot layouts are weird
	if dashboard.get_parent():
		dashboard.get_parent().remove_child(dashboard)
	if event_card.get_parent():
		event_card.get_parent().remove_child(event_card)

	dashboard.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dashboard.custom_minimum_size = Vector2(0, 0)
	var viewport_frame = dashboard.visual_frame if ("visual_frame" in dashboard and dashboard.visual_frame) else dashboard.get_node_or_null("VBoxContainer/PanelContainer2")
	if viewport_frame:
		viewport_frame.custom_minimum_size = Vector2(0, 320)
	desktop_left_vbox.add_child(dashboard)

	event_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	event_card.custom_minimum_size = Vector2(0, 0)
	desktop_right_vbox.add_child(event_card)

func _apply_mobile_layout() -> void:
	current_mode = LayoutMode.MOBILE_STACK
	desktop_hbox.visible = false
	mobile_scroll.visible = true

	if dashboard.get_parent():
		dashboard.get_parent().remove_child(dashboard)
	if event_card.get_parent():
		event_card.get_parent().remove_child(event_card)

	dashboard.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	dashboard.custom_minimum_size = Vector2(0, 420)
	var viewport_frame = dashboard.visual_frame if ("visual_frame" in dashboard and dashboard.visual_frame) else dashboard.get_node_or_null("VBoxContainer/PanelContainer2")
	if viewport_frame:
		viewport_frame.custom_minimum_size = Vector2(0, 240)
	mobile_vbox.add_child(dashboard)

	event_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	event_card.custom_minimum_size = Vector2(0, 520)
	mobile_vbox.add_child(event_card)

func _on_viewport_size_changed() -> void:
	_update_responsive_layout()

func _connect_subsystems() -> void:
	if dashboard:
		dashboard.open_nasa_attribution_requested.connect(_on_open_nasa_modal)
		if dashboard.has_signal("menu_requested"):
			dashboard.menu_requested.connect(_on_open_in_game_menu)

	if event_card:
		event_card.vocab_requested.connect(_on_vocab_requested)

	if end_summary:
		end_summary.play_again_requested.connect(_on_play_again)
		end_summary.open_nasa_modal_requested.connect(_on_open_nasa_modal)
		if end_summary.has_signal("return_to_menu_requested"):
			end_summary.return_to_menu_requested.connect(_on_return_to_main_menu)

	if main_menu:
		main_menu.start_game_requested.connect(_on_start_mission)
		main_menu.restart_game_requested.connect(_on_restart_mission)
		main_menu.resume_game_requested.connect(_on_resume_mission)
		if main_menu.has_signal("exit_to_menu_requested"):
			main_menu.exit_to_menu_requested.connect(_on_exit_to_menu)

func _on_start_mission() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("start_gameplay"):
		audio_manager.start_gameplay()
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.start_mission()

func _on_restart_mission() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("start_gameplay"):
		audio_manager.start_gameplay()
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.start_mission()

func _on_resume_mission() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("resume_gameplay"):
		audio_manager.resume_gameplay()

func _on_open_in_game_menu() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("pause_ambience"):
		audio_manager.pause_ambience()
	if main_menu and main_menu.has_method("show_main_menu"):
		main_menu.show_main_menu(true)

func _on_exit_to_menu() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager:
		if audio_manager.has_method("stop_ambience"):
			audio_manager.stop_ambience()
		if audio_manager.has_method("play_menu_music"):
			audio_manager.play_menu_music()
	var game_state = get_node_or_null("/root/GameState")
	if game_state and game_state.has_method("start_mission"):
		game_state.start_mission()
	if main_menu and main_menu.has_method("show_main_menu"):
		main_menu.show_main_menu(false)

func _on_return_to_main_menu() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager:
		if audio_manager.has_method("stop_ambience"):
			audio_manager.stop_ambience()
		if audio_manager.has_method("play_menu_music"):
			audio_manager.play_menu_music()
	if main_menu and main_menu.has_method("show_main_menu"):
		main_menu.show_main_menu(false)

func _on_open_nasa_modal() -> void:
	if nasa_modal and nasa_modal.has_method("show_modal"):
		nasa_modal.show_modal()

func _on_vocab_requested(term: String, definition: String) -> void:
	if vocab_modal and vocab_modal.has_method("show_vocab"):
		vocab_modal.show_vocab(term, definition)

func _on_play_again() -> void:
	var audio_manager = get_node_or_null("/root/AudioManager")
	if audio_manager and audio_manager.has_method("start_gameplay"):
		audio_manager.start_gameplay()
	var game_state = get_node_or_null("/root/GameState")
	if game_state:
		game_state.start_mission()
